//! Migrates the database of the previous version of Chimithèque (Go) into a
//! new database, and cleans its values with the rules of `chimitheque_types`.
//!
//! The data is converted by `migration.sql`, with the SQL functions of
//! [`clean`] for the values: see the policy there. The migrated data is then
//! checked as the backend would: the values with the rules of
//! `chimitheque_types` ([`check::check_values`]), the rules across rows
//! ([`rules::RULES`]) and the foreign keys. The migration
//! runs in one transaction: on the first error, or if a check fails, nothing
//! is written, and the new database file is removed.

use chimitheque_db::init::create_tables;
use log::info;
use rusqlite::{Connection, OpenFlags};
use std::{error::Error, fs, path::Path};

/// The read-only check of the migrated values.
pub mod check;
/// The SQL functions that clean the values of the previous version.
pub mod clean;
/// The rules of the data across rows.
pub mod rules;

/// The conversion of the data of the previous version, attached as `Y`.
const MIGRATION: &str = include_str!("migration.sql");

/// Migrates the database of the previous version at `old_db_path` into a new
/// database at `new_db_path`, which must not exist.
///
/// # Errors
///
/// Returns an error, and creates nothing, if the new database exists, if an
/// email of the previous version is invalid (all are listed), if the
/// migration fails, or if the migrated data does not pass the checks (all
/// the problems are listed).
pub fn migrate(old_db_path: &str, new_db_path: &str) -> Result<(), Box<dyn Error + Send + Sync>> {
    if Path::new(new_db_path).exists() {
        return Err(format!("{new_db_path} exists: the migration creates a new database").into());
    }

    let old_db = Connection::open_with_flags(old_db_path, OpenFlags::SQLITE_OPEN_READ_ONLY)?;
    let invalid_emails = invalid_emails(&old_db)?;
    if !invalid_emails.is_empty() {
        return Err(format!(
            "invalid emails, to fix in the previous version:\n{}",
            invalid_emails.join("\n")
        )
        .into());
    }
    drop(old_db);

    let migrated = migrate_into(old_db_path, new_db_path);
    if migrated.is_err() {
        // Created above: its tables, without data.
        let _ = fs::remove_file(new_db_path);
    }
    migrated
}

/// Creates the new database at `new_db_path`, and migrates the database at
/// `old_db_path` into it.
fn migrate_into(old_db_path: &str, new_db_path: &str) -> Result<(), Box<dyn Error + Send + Sync>> {
    let mut db = Connection::open(new_db_path)?;
    clean::register_clean_functions(&db)?;
    create_tables(&mut db)?;

    // Read-only: the previous version is never changed.
    db.execute("ATTACH DATABASE ?1 AS Y", [read_only_uri(old_db_path)])?;

    // The rows are copied with their ids, in any order: the foreign keys are
    // checked at the end. Set outside of the transaction, where SQLite ignores
    // it.
    db.pragma_update(None, "foreign_keys", false)?;

    info!("migrating {old_db_path} into {new_db_path}");
    let db_transaction = db.transaction()?;
    db_transaction.execute_batch(MIGRATION)?;

    info!("checking the migrated data");
    let problems = problems(&db_transaction)?;
    if !problems.is_empty() {
        // The transaction is rolled back when dropped.
        return Err(format!(
            "the migrated data does not pass the checks, nothing written:\n{}",
            problems.join("\n")
        )
        .into());
    }
    db_transaction.commit()?;

    db.execute("DETACH DATABASE Y", [])?;
    db.pragma_update(None, "foreign_keys", true)?;

    info!("migration done");
    Ok(())
}

/// The invalid emails of the database of the previous version: they can not
/// be dropped, the people are identified by their email.
///
/// # Errors
///
/// Returns the database errors.
pub fn invalid_emails(old_db: &Connection) -> Result<Vec<String>, Box<dyn Error + Send + Sync>> {
    let people: Vec<(i64, Option<String>)> = old_db
        .prepare("SELECT person_id, person_email FROM person ORDER BY person_id")?
        .query_map([], |row| Ok((row.get(0)?, row.get(1)?)))?
        .collect::<Result<_, _>>()?;

    Ok(people
        .into_iter()
        .filter_map(|(id, email)| {
            let email = email.unwrap_or_default();
            clean::email(&email)
                .err()
                .map(|err| format!("person {id} '{email}': {err}"))
        })
        .collect())
}

/// The problems of the data of a database, as the backend would see them:
/// invalid values (see [`check::check_values`]), broken rules across rows,
/// and broken foreign keys.
///
/// # Errors
///
/// Returns the database errors.
pub fn problems(db: &Connection) -> Result<Vec<String>, Box<dyn Error + Send + Sync>> {
    let mut problems = check::check_values(db)?;

    problems.extend(
        rules::broken_rules(db)?
            .into_iter()
            .map(|rule| format!("broken rule: {rule}")),
    );

    // Of the main database only: the previous version, attached, did not
    // enforce the foreign keys.
    let foreign_keys: Vec<String> = db
        .prepare("PRAGMA main.foreign_key_check")?
        .query_map([], |row| {
            Ok(format!(
                "{} {}: missing {}",
                row.get::<_, String>(0)?,
                row.get::<_, Option<i64>>(1)?
                    .map_or("-".to_string(), |rowid| rowid.to_string()),
                row.get::<_, String>(2)?
            ))
        })?
        .collect::<Result<_, _>>()?;
    problems.extend(
        foreign_keys
            .into_iter()
            .map(|foreign_key| format!("broken foreign key: {foreign_key}")),
    );

    Ok(problems)
}

/// The SQLite URI of the database at `path`, opened read-only.
fn read_only_uri(path: &str) -> String {
    let path = path
        .replace('%', "%25")
        .replace('?', "%3f")
        .replace('#', "%23");
    format!("file:{path}?mode=ro")
}

#[cfg(test)]
#[path = "lib_tests.rs"]
mod lib_tests;
