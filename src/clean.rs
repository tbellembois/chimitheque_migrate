//! The cleaning of the values of the previous version, with the rules of
//! `chimitheque_types`: the SQL functions called by `migration.sql`.
//!
//! Each function returns the value as the backend would save it, and logs
//! what happens to an invalid one: `migration.sql` calls them once per row.
//!
//! - An invalid optional value is dropped (NULL), with an error log.
//! - An invalid label is not copied (NULL), with an error log: the rows that
//!   refer to it lose it.
//! - The rows of the same cleaned label are merged, with an info log.
//! - An entity name of another row gets the id of its row as suffix (`B_4`),
//!   an email of another row as plus address (`user+8@x`), with an error log.
//! - An empty entity or store location name gets its id as placeholder, a
//!   product whose name is not copied the name `UNNAMED <id>`, with an error
//!   log.
//! - A biological product or a consumable without producer reference gets
//!   the unknown one, with an error log.

use chimitheque_types::{
    casnumber::CasNumber, category::Category, cenumber::CeNumber, classofcompound::ClassOfCompound,
    empiricalformula::EmpiricalFormula, entity::Entity, error::ValidationError,
    hazardstatement::HazardStatement, linearformula::LinearFormula, name::Name, person::Person,
    physicalstate::PhysicalState, precautionarystatement::PrecautionaryStatement,
    producer::Producer, producerref::ProducerRef, productconcentration, productnumberperbag,
    productnumberpercarton, producttemperature, signalword::SignalWord, storage::Storage,
    storelocation::StoreLocation, supplier::Supplier, supplierref::SupplierRef, tag::Tag,
    unit::Unit,
};
use chimitheque_utils::string::clean_optional_text;
use chrono::DateTime;
use log::{error, info};
use rusqlite::{Connection, functions::FunctionFlags, types::Value};

/// A valid hazard reference, to check the other fields of a hazard statement
/// alone.
const VALID_HAZARD_REFERENCE: &str = "H200";
/// A valid precautionary reference, to check the label of a precautionary
/// statement alone.
const VALID_PRECAUTIONARY_REFERENCE: &str = "P101";
/// A valid CAS number, to check the CMR codes of a CAS number alone.
const VALID_CAS_NUMBER: &str = "7732-18-5";

/// Registers the SQL functions of this module on the connection.
pub fn register_clean_functions(db_connection: &Connection) -> rusqlite::Result<()> {
    // Not deterministic: they log.
    let flags = FunctionFlags::SQLITE_UTF8;

    // clean_label(kind, id, label): the cleaned label, NULL if invalid.
    db_connection.create_scalar_function("clean_label", 3, flags, |ctx| {
        let (kind, id, value): (String, i64, Option<String>) =
            (ctx.get(0)?, ctx.get(1)?, ctx.get(2)?);
        let value = value.unwrap_or_default();
        Ok(label(&kind, &value)
            .inspect_err(|err| {
                error!(
                    "{} {id} '{value}': {err}: {}",
                    table(&kind),
                    label_consequence(&kind)
                );
            })
            .ok())
    })?;

    // merged(kind, id, label, first_id): the id of the row of the same label
    // the row is merged into, NULL for a NULL label.
    db_connection.create_scalar_function("merged", 4, flags, |ctx| {
        let (kind, id, label, first_id): (String, i64, Option<String>, i64) =
            (ctx.get(0)?, ctx.get(1)?, ctx.get(2)?, ctx.get(3)?);
        Ok(label.map(|label| {
            if id != first_id {
                info!("{kind} {id} '{label}': merged into {kind} {first_id}");
            }
            first_id
        }))
    })?;

    // suffixed(kind, id, label, first_id): the label, with the id as suffix
    // when another row (first_id) has it: see `suffix`.
    db_connection.create_scalar_function("suffixed", 4, flags, |ctx| {
        let (kind, id, label, first_id): (String, i64, String, i64) =
            (ctx.get(0)?, ctx.get(1)?, ctx.get(2)?, ctx.get(3)?);
        Ok(if id == first_id {
            label
        } else {
            let suffixed = suffix(&kind, &label, id);
            error!("{kind} {id} '{label}': the one of {kind} {first_id}: renamed '{suffixed}'");
            suffixed
        })
    })?;

    // clean_entity_name(id, name): the cleaned name, or the id.
    db_connection.create_scalar_function("clean_entity_name", 2, flags, |ctx| {
        let (id, value): (i64, Option<String>) = (ctx.get(0)?, ctx.get(1)?);
        Ok(name_or_placeholder("entity", id, value, entity_name))
    })?;

    // clean_store_location_name(id, name): the cleaned name, or the id.
    db_connection.create_scalar_function("clean_store_location_name", 2, flags, |ctx| {
        let (id, value): (i64, Option<String>) = (ctx.get(0)?, ctx.get(1)?);
        Ok(name_or_placeholder(
            "store_location",
            id,
            value,
            store_location_name,
        ))
    })?;

    // clean_email(id, email): the cleaned email, NULL if invalid. The emails
    // are checked before the migration: see `invalid_emails`.
    db_connection.create_scalar_function("clean_email", 2, flags, |ctx| {
        let (id, value): (i64, Option<String>) = (ctx.get(0)?, ctx.get(1)?);
        let value = value.unwrap_or_default();
        Ok(email(&value)
            .inspect_err(|err| error!("person {id} '{value}': {err}"))
            .ok())
    })?;

    // clean_text(text): the cleaned optional text, NULL if empty.
    db_connection.create_scalar_function("clean_text", 1, flags, |ctx| {
        let mut value: Option<String> = ctx.get(0)?;
        clean_optional_text(&mut value);
        Ok(value)
    })?;

    // clean_cmr(kind, id, codes): the cleaned CMR codes of a CAS number or a
    // hazard statement, NULL if invalid.
    db_connection.create_scalar_function("clean_cmr", 3, flags, |ctx| {
        let (kind, id, value): (String, i64, Option<String>) =
            (ctx.get(0)?, ctx.get(1)?, ctx.get(2)?);
        Ok(cmr(&kind, value.clone()).unwrap_or_else(|err| {
            error!(
                "{kind} {id} '{}': {err}: dropped",
                value.unwrap_or_default()
            );
            None
        }))
    })?;

    // clean_color(id, color): the cleaned color of a store location, NULL if
    // invalid.
    db_connection.create_scalar_function("clean_color", 2, flags, |ctx| {
        let (id, value): (i64, Option<String>) = (ctx.get(0)?, ctx.get(1)?);
        Ok(color(value.clone()).unwrap_or_else(|err| {
            error!(
                "store_location {id} '{}': {err}: dropped",
                value.unwrap_or_default()
            );
            None
        }))
    })?;

    // clean_number(field, id, number): the number of a product or a storage,
    // NULL if invalid.
    db_connection.create_scalar_function("clean_number", 3, flags, |ctx| {
        let (field, id, value): (String, i64, Value) = (ctx.get(0)?, ctx.get(1)?, ctx.get(2)?);
        Ok(match number(&field, &value) {
            Ok(number) => number,
            Err(err) => {
                error!(
                    "{} {id} {}: {err}: dropped",
                    table(&field),
                    sql_text(&value)
                );
                Value::Null
            }
        })
    })?;

    // clean_date(field, id, date, entry_date): the date of a storage, a
    // timestamp, NULL if invalid.
    db_connection.create_scalar_function("clean_date", 4, flags, |ctx| {
        let (field, id, date, entry_date): (String, i64, Option<i64>, Option<i64>) =
            (ctx.get(0)?, ctx.get(1)?, ctx.get(2)?, ctx.get(3)?);
        Ok(
            storage_date(&field, date, entry_date).unwrap_or_else(|err| {
                error!("storage {id}: {err}: dropped");
                None
            }),
        )
    })?;

    // unnamed_product(id, old_name): the placeholder name of a product whose
    // name is not copied.
    db_connection.create_scalar_function("unnamed_product", 2, flags, |ctx| {
        let (id, old_name): (i64, Option<i64>) = (ctx.get(0)?, ctx.get(1)?);
        let name = format!("UNNAMED {id}");
        error!(
            "product {id}: its name {} is not copied: renamed '{name}'",
            old_name.map_or("-".to_string(), |old_name| old_name.to_string())
        );
        Ok(name)
    })?;

    // unknown_producer_ref(id, type, old_producer_ref, unknown_ref): the
    // unknown producer reference, for a product that needs one.
    db_connection.create_scalar_function("unknown_producer_ref", 4, flags, |ctx| {
        let (id, product_type, old_ref, unknown_ref): (i64, String, Option<i64>, i64) =
            (ctx.get(0)?, ctx.get(1)?, ctx.get(2)?, ctx.get(3)?);
        let reason = old_ref.map_or("without producer reference".to_string(), |old_ref| {
            format!("whose producer reference {old_ref} is not copied")
        });
        error!(
            "product {id}: a {product_type} product {reason}: given the unknown reference of the unknown producer"
        );
        Ok(unknown_ref)
    })?;

    Ok(())
}

/// The label of the row `id`, of a `kind` of row, with the id as suffix: after
/// `_` for an entity name, `B_4`, as plus address for an email, `user+8@x`,
/// valid (the domain of an email can not have a `_`).
fn suffix(kind: &str, label: &str, id: i64) -> String {
    match (kind, label.rsplit_once('@')) {
        ("person", Some((local_part, domain))) => format!("{local_part}+{id}@{domain}"),
        _ => format!("{label}_{id}"),
    }
}

/// A SQL value, for the logs.
fn sql_text(value: &Value) -> String {
    match value {
        Value::Null => "NULL".to_string(),
        Value::Integer(integer) => integer.to_string(),
        Value::Real(real) => real.to_string(),
        Value::Text(text) => format!("'{text}'"),
        Value::Blob(_) => "a blob".to_string(),
    }
}

/// The table of a kind of label, or of a field: the text before its last
/// `_`-separated word that is a table name, e.g. `cas_number` for
/// `cas_number`, `hazard_statement` for `hazard_statement_label`.
fn table(kind: &str) -> &str {
    for table in [
        "hazard_statement",
        "precautionary_statement",
        "product",
        "storage",
    ] {
        if kind.starts_with(table) {
            return table;
        }
    }
    kind
}

/// What happens to an invalid label of the kind.
fn label_consequence(kind: &str) -> &'static str {
    match kind {
        "name" => "not copied: its synonyms are dropped, its products get a placeholder name",
        "producer" | "supplier" => "not copied, with its references",
        "producer_ref" => {
            "not copied: its products lose it, a biological product or a consumable gets the unknown one"
        }
        "unit" => "not copied: its products and storages get the default unit",
        _ => "not copied: its products lose it",
    }
}

/// Cleans a label of the kind, e.g. `category` or `hazard_statement_label`,
/// with the rules of its type.
///
/// # Errors
///
/// Returns why the label is invalid.
pub(crate) fn label(kind: &str, value: &str) -> Result<String, ValidationError> {
    let value = value.to_string();
    match kind {
        "category" => {
            let mut item = Category {
                category_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.category_label)
        }
        "class_of_compound" => {
            let mut item = ClassOfCompound {
                class_of_compound_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.class_of_compound_label)
        }
        "physical_state" => {
            let mut item = PhysicalState {
                physical_state_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.physical_state_label)
        }
        "signal_word" => {
            let mut item = SignalWord {
                signal_word_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.signal_word_label)
        }
        "tag" => {
            let mut item = Tag {
                tag_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.tag_label)
        }
        "producer" => {
            let mut item = Producer {
                producer_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.producer_label)
        }
        "supplier" => {
            let mut item = Supplier {
                supplier_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.supplier_label)
        }
        // The producer and the supplier are checked in their own table: an id
        // skips them.
        "producer_ref" => {
            let mut item = ProducerRef {
                producer_ref_label: value,
                producer: Producer {
                    producer_id: Some(0),
                    ..Default::default()
                },
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.producer_ref_label)
        }
        "supplier_ref" => {
            let mut item = SupplierRef {
                supplier_ref_label: value,
                supplier: Supplier {
                    supplier_id: Some(0),
                    ..Default::default()
                },
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.supplier_ref_label)
        }
        "name" => {
            let mut item = Name {
                name_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.name_label)
        }
        "empirical_formula" => {
            let mut item = EmpiricalFormula {
                empirical_formula_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.empirical_formula_label)
        }
        "linear_formula" => {
            let mut item = LinearFormula {
                linear_formula_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.linear_formula_label)
        }
        // The CMR codes are checked by `cmr`.
        "cas_number" => {
            let mut item = CasNumber {
                cas_number_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.cas_number_label)
        }
        "ce_number" => {
            let mut item = CeNumber {
                ce_number_label: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.ce_number_label)
        }
        // The multiplier is checked by migration.sql.
        "unit" => {
            let mut item = Unit {
                unit_label: value,
                unit_multiplier: 1.0,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.unit_label)
        }
        // A field of a statement, the other one valid.
        "hazard_statement_reference" => {
            let mut item = HazardStatement {
                hazard_statement_label: "-".to_string(),
                hazard_statement_reference: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.hazard_statement_reference)
        }
        "hazard_statement_label" => {
            let mut item = HazardStatement {
                hazard_statement_label: value,
                hazard_statement_reference: VALID_HAZARD_REFERENCE.to_string(),
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.hazard_statement_label)
        }
        "precautionary_statement_reference" => {
            let mut item = PrecautionaryStatement {
                precautionary_statement_label: "-".to_string(),
                precautionary_statement_reference: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.precautionary_statement_reference)
        }
        "precautionary_statement_label" => {
            let mut item = PrecautionaryStatement {
                precautionary_statement_label: value,
                precautionary_statement_reference: VALID_PRECAUTIONARY_REFERENCE.to_string(),
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.precautionary_statement_label)
        }
        _ => panic!("unknown kind of label: {kind}"),
    }
}

/// Cleans an entity name.
///
/// # Errors
///
/// Returns why the name is invalid.
pub(crate) fn entity_name(value: &str) -> Result<String, ValidationError> {
    let mut entity = Entity {
        entity_name: value.to_string(),
        ..Default::default()
    };
    entity.sanitize_and_validate().map(|()| entity.entity_name)
}

/// Cleans a store location name.
///
/// # Errors
///
/// Returns why the name is invalid.
pub(crate) fn store_location_name(value: &str) -> Result<String, ValidationError> {
    let mut store_location = StoreLocation {
        store_location_name: value.to_string(),
        ..Default::default()
    };
    store_location
        .sanitize_and_validate()
        .map(|()| store_location.store_location_name)
}

/// Cleans a required name, or returns the id as placeholder, logged.
fn name_or_placeholder(
    table: &str,
    id: i64,
    value: Option<String>,
    clean: fn(&str) -> Result<String, ValidationError>,
) -> String {
    let value = value.unwrap_or_default();
    clean(&value).unwrap_or_else(|err| {
        let placeholder = id.to_string();
        error!("{table} {id} '{value}': {err}: renamed '{placeholder}'");
        placeholder
    })
}

/// Cleans an email: trimmed and lowercased.
///
/// # Errors
///
/// Returns why the email is invalid.
pub fn email(value: &str) -> Result<String, ValidationError> {
    let mut person = Person {
        person_email: value.to_string(),
        ..Default::default()
    };
    person.sanitize_and_validate().map(|()| person.person_email)
}

/// Cleans the CMR codes of a CAS number or a hazard statement (`kind`).
///
/// # Errors
///
/// Returns why the codes are invalid.
pub(crate) fn cmr(kind: &str, value: Option<String>) -> Result<Option<String>, ValidationError> {
    match kind {
        "cas_number" => {
            let mut item = CasNumber {
                cas_number_label: VALID_CAS_NUMBER.to_string(),
                cas_number_cmr: value,
                ..Default::default()
            };
            item.sanitize_and_validate().map(|()| item.cas_number_cmr)
        }
        "hazard_statement" => {
            let mut item = HazardStatement {
                hazard_statement_label: "-".to_string(),
                hazard_statement_reference: VALID_HAZARD_REFERENCE.to_string(),
                hazard_statement_cmr: value,
                ..Default::default()
            };
            item.sanitize_and_validate()
                .map(|()| item.hazard_statement_cmr)
        }
        _ => panic!("unknown kind of CMR codes: {kind}"),
    }
}

/// Cleans a store location color.
///
/// # Errors
///
/// Returns why the color is invalid.
pub(crate) fn color(value: Option<String>) -> Result<Option<String>, ValidationError> {
    let mut store_location = StoreLocation {
        store_location_name: "-".to_string(),
        store_location_color: value,
        ..Default::default()
    };
    store_location
        .sanitize_and_validate()
        .map(|()| store_location.store_location_color)
}

/// Checks a number of a product or a storage (`field`, e.g.
/// `product_temperature`), of any SQL type in the previous version. A count
/// (a number per carton or per bag, a number of bags or of cartons) is an
/// integer; one of 0 meant none in the previous version: it becomes NULL.
///
/// # Errors
///
/// Returns why the number is invalid.
pub(crate) fn number(field: &str, value: &Value) -> Result<Value, ValidationError> {
    let (field, is_count): (&'static str, bool) = match field {
        "product_concentration" => ("product_concentration", false),
        "product_temperature" => ("product_temperature", false),
        "product_number_per_carton" => ("product_number_per_carton", true),
        "product_number_per_bag" => ("product_number_per_bag", true),
        "storage_quantity" => ("storage_quantity", false),
        "storage_concentration" => ("storage_concentration", false),
        "storage_number_of_bag" => ("storage_number_of_bag", true),
        "storage_number_of_carton" => ("storage_number_of_carton", true),
        _ => panic!("unknown number: {field}"),
    };
    let not_a_number = || ValidationError::InvalidFormat {
        field,
        expected: if is_count { "an integer" } else { "a number" },
    };

    // Integer values are small: exact as f64.
    #[allow(clippy::cast_precision_loss)]
    let number = match value {
        Value::Null => return Ok(Value::Null),
        Value::Integer(integer) => *integer as f64,
        Value::Real(real) => *real,
        Value::Text(text) if text.trim().is_empty() => return Ok(Value::Null),
        Value::Text(text) => text.trim().parse().map_err(|_| not_a_number())?,
        Value::Blob(_) => return Err(not_a_number()),
    };

    if !is_count {
        let value = Some(number);
        // A unit: only the number is checked.
        let unit = Some(Unit::default());
        match field {
            "product_concentration" => productconcentration::sanitize_and_validate(value),
            "product_temperature" => producttemperature::sanitize_and_validate(value),
            "storage_quantity" => Storage {
                storage_quantity: value,
                unit_quantity: unit,
                ..Default::default()
            }
            .sanitize_and_validate(),
            _ => Storage {
                storage_concentration: value,
                unit_concentration: unit,
                ..Default::default()
            }
            .sanitize_and_validate(),
        }?;
        return Ok(Value::Real(number));
    }

    if number == 0.0 {
        return Ok(Value::Null);
    }
    if number.fract() != 0.0 || number.abs() > 1e15 {
        return Err(not_a_number());
    }
    // Checked above: an integer in range.
    #[allow(clippy::cast_possible_truncation)]
    let count = number as i64;
    let positive = ValidationError::OutOfRange {
        field,
        expected: "greater than 0",
    };
    match field {
        "product_number_per_carton" => productnumberpercarton::sanitize_and_validate(Some(count)),
        "product_number_per_bag" => productnumberperbag::sanitize_and_validate(Some(count)),
        "storage_number_of_bag" => Storage {
            storage_number_of_bag: Some(u64::try_from(count).map_err(|_| positive)?),
            ..Default::default()
        }
        .sanitize_and_validate(),
        _ => Storage {
            storage_number_of_carton: Some(u64::try_from(count).map_err(|_| positive)?),
            ..Default::default()
        }
        .sanitize_and_validate(),
    }?;
    Ok(Value::Integer(count))
}

/// Checks a date of a storage (`field`: `storage_exit_date`,
/// `storage_opening_date` or `storage_expiration_date`), a timestamp, against
/// its entry date.
///
/// # Errors
///
/// Returns why the date is invalid.
pub(crate) fn storage_date(
    field: &str,
    date: Option<i64>,
    entry_date: Option<i64>,
) -> Result<Option<i64>, ValidationError> {
    let to_date = |timestamp: Option<i64>| timestamp.and_then(|t| DateTime::from_timestamp(t, 0));
    let mut storage = Storage {
        storage_entry_date: to_date(entry_date),
        ..Default::default()
    };
    match field {
        "storage_exit_date" => storage.storage_exit_date = to_date(date),
        "storage_opening_date" => storage.storage_opening_date = to_date(date),
        "storage_expiration_date" => storage.storage_expiration_date = to_date(date),
        _ => panic!("unknown date: {field}"),
    }
    storage.sanitize_and_validate().map(|()| date)
}

#[cfg(test)]
#[path = "clean_tests.rs"]
mod clean_tests;
