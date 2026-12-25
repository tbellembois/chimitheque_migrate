use rusqlite::Connection;

/// The rules of the data across rows, checked by the `chimitheque_back`
/// handlers and not by the schema of `chimitheque_db`, each with the query of
/// the rows that break it: keep them up to date with the handlers and the
/// schema. The rules of the values are checked by `chimitheque_types` (see
/// [`crate::check`]). A store location that can not store, an
/// archived storage, or a borrower out of the entity of the storage are not
/// rules of the stored data: they can happen after a storage or a borrowing.
pub const RULES: [(&str, &str); 9] = [
    (
        "a store location is in the entity of its parent",
        "SELECT 1 FROM store_location child
         JOIN store_location parent ON parent.store_location_id = child.store_location
         WHERE parent.entity <> child.entity",
    ),
    (
        "a store location is not inside itself",
        "WITH RECURSIVE ancestor (store_location_id, ancestor_id) AS (
             SELECT store_location_id, store_location FROM store_location
             WHERE store_location IS NOT NULL
             UNION
             SELECT ancestor.store_location_id, store_location.store_location FROM ancestor
             JOIN store_location ON store_location.store_location_id = ancestor.ancestor_id
             WHERE store_location.store_location IS NOT NULL)
         SELECT 1 FROM ancestor WHERE ancestor_id = store_location_id",
    ),
    (
        "a storage history row belongs to a current storage",
        "SELECT 1 FROM storage history
         JOIN storage current ON current.storage_id = history.storage
         WHERE current.storage IS NOT NULL",
    ),
    (
        "a storage history row is not borrowed",
        "SELECT 1 FROM borrowing
         JOIN storage ON storage_id = borrowing.storage
         WHERE storage.storage IS NOT NULL",
    ),
    (
        "an admin has no entity",
        "SELECT 1 FROM admin JOIN personentities ON personentities_person_id = admin_person_id",
    ),
    (
        "an admin manages no entity",
        "SELECT 1 FROM admin JOIN entitypeople ON entitypeople_person_id = admin_person_id",
    ),
    (
        "an admin has no permission",
        "SELECT 1 FROM admin JOIN permission ON person = admin_person_id",
    ),
    (
        "a manager is a member of the entities they manage, and only has storages permissions, on the entities they do not manage",
        "SELECT 1 FROM entitypeople
         WHERE NOT EXISTS (SELECT 1 FROM personentities
                 WHERE personentities_person_id = entitypeople_person_id
                     AND personentities_entity_id = entitypeople_entity_id)
             OR EXISTS (SELECT 1 FROM permission
                 WHERE person = entitypeople_person_id
                     AND (permission_entity IS NULL OR permission_entity = entitypeople_entity_id))",
    ),
    (
        "a person has no permission outside their entities",
        "SELECT 1 FROM permission
         WHERE NOT EXISTS (SELECT 1 FROM personentities
             WHERE personentities_person_id = person
                 AND (permission_entity IS NULL OR personentities_entity_id = permission_entity))",
    ),
];

/// Returns the [`RULES`] the data breaks.
///
/// # Errors
///
/// Returns the database errors.
pub fn broken_rules(db: &Connection) -> rusqlite::Result<Vec<&'static str>> {
    let mut broken = Vec::new();
    for (rule, sql) in RULES {
        if db.query_row(&format!("SELECT EXISTS ({sql})"), [], |row| row.get(0))? {
            broken.push(rule);
        }
    }
    Ok(broken)
}

#[cfg(test)]
#[path = "rules_tests.rs"]
mod rules_tests;
