#![allow(clippy::unwrap_used)]

use crate::clean::*;
use rusqlite::{Connection, types::Value};

#[test]
fn label_cleans_with_the_rules_of_the_type() {
    for (kind, value, expected) in [
        ("category", " solvents ", Some("solvents")),
        ("name", " ethyl  alcohol ", Some("ETHYL ALCOHOL")),
        ("empirical_formula", "OC3H6", Some("C3H6O")),
        ("cas_number", " 7732-18-5 ", Some("7732-18-5")),
        ("cas_number", "7732-18-4", None),
        ("ce_number", "200-578-6", Some("200-578-6")),
        ("ce_number", "000-000-0", None),
        ("hazard_statement_reference", " H350 ", Some("H350")),
        ("hazard_statement_reference", "not an H", None),
        ("hazard_statement_label", " ", None),
        ("precautionary_statement_reference", "P101", Some("P101")),
        ("precautionary_statement_reference", "H350", None),
        ("producer_ref", " REF ", Some("REF")),
        ("unit", " mL ", Some("mL")),
        ("tag", "  ", None),
    ] {
        assert_eq!(
            label(kind, value).ok().as_deref(),
            expected,
            "{kind} '{value}'"
        );
    }
}

#[test]
fn names_and_emails() {
    assert_eq!(entity_name(" lab ").unwrap(), "lab");
    assert!(entity_name(" ").is_err());
    assert_eq!(store_location_name(" shelf ").unwrap(), "shelf");
    assert!(store_location_name("").is_err());
    assert_eq!(email(" User@X ").unwrap(), "user@x");
    assert!(email("not an email").is_err());
}

#[test]
fn optional_values() {
    assert_eq!(
        cmr("cas_number", Some(" C1A ".to_string())).unwrap(),
        Some("C1A".to_string())
    );
    assert!(cmr("hazard_statement", Some("bad".to_string())).is_err());
    assert_eq!(
        cmr("hazard_statement", Some(" ".to_string())).unwrap(),
        None
    );
    assert_eq!(
        color(Some(" #00FF00 ".to_string())).unwrap(),
        Some("#00FF00".to_string())
    );
    assert!(color(Some("red".to_string())).is_err());
}

#[test]
fn numbers() {
    for (field, value, expected) in [
        (
            "product_temperature",
            Value::Integer(-20),
            Some(Value::Real(-20.0)),
        ),
        (
            "product_temperature",
            Value::Text(" 4.5 ".into()),
            Some(Value::Real(4.5)),
        ),
        ("product_temperature", Value::Text("abc".into()), None),
        (
            "product_temperature",
            Value::Text(" ".into()),
            Some(Value::Null),
        ),
        ("product_concentration", Value::Real(-1.0), None),
        ("storage_quantity", Value::Real(0.0), Some(Value::Real(0.0))),
        ("storage_quantity", Value::Integer(-1), None),
        ("storage_concentration", Value::Null, Some(Value::Null)),
        // A count of 0 is none.
        (
            "product_number_per_carton",
            Value::Integer(0),
            Some(Value::Null),
        ),
        (
            "product_number_per_carton",
            Value::Integer(10),
            Some(Value::Integer(10)),
        ),
        ("product_number_per_bag", Value::Integer(-2), None),
        ("storage_number_of_bag", Value::Real(1.5), None),
        (
            "storage_number_of_bag",
            Value::Integer(0),
            Some(Value::Null),
        ),
        ("storage_number_of_carton", Value::Integer(-1), None),
        (
            "storage_number_of_carton",
            Value::Real(3.0),
            Some(Value::Integer(3)),
        ),
    ] {
        assert_eq!(number(field, &value).ok(), expected, "{field} {value:?}");
    }
}

#[test]
fn storage_dates() {
    let day = 86_400;
    assert_eq!(
        storage_date("storage_exit_date", Some(2 * day), Some(day)).unwrap(),
        Some(2 * day)
    );
    assert!(storage_date("storage_opening_date", Some(day), Some(2 * day)).is_err());
    // Without entry date, any date.
    assert_eq!(
        storage_date("storage_expiration_date", Some(day), None).unwrap(),
        Some(day)
    );
}

#[test]
fn sql_functions() {
    let db = Connection::open_in_memory().unwrap();
    register_clean_functions(&db).unwrap();

    let text = |sql: &str| -> Option<String> { db.query_row(sql, [], |row| row.get(0)).unwrap() };
    let integer = |sql: &str| -> Option<i64> { db.query_row(sql, [], |row| row.get(0)).unwrap() };

    assert_eq!(
        text("SELECT clean_label('name', 1, ' water ')"),
        Some("WATER".into())
    );
    assert_eq!(text("SELECT clean_label('name', 1, NULL)"), None);
    assert_eq!(integer("SELECT merged('name', 2, 'WATER', 1)"), Some(1));
    assert_eq!(integer("SELECT merged('name', 2, NULL, 1)"), None);
    assert_eq!(
        text("SELECT suffixed('entity', 1, 'B', 1)"),
        Some("B".into())
    );
    assert_eq!(
        text("SELECT suffixed('entity', 4, 'B', 1)"),
        Some("B_4".into())
    );
    assert_eq!(
        text("SELECT suffixed('person', 8, 'user@x', 3)"),
        Some("user+8@x".into())
    );
    assert_eq!(text("SELECT clean_entity_name(5, ' ')"), Some("5".into()));
    assert_eq!(
        text("SELECT clean_store_location_name(7, NULL)"),
        Some("7".into())
    );
    assert_eq!(text("SELECT clean_email(1, ' A@X ')"), Some("a@x".into()));
    assert_eq!(text("SELECT clean_text('  a   b ')"), Some("a b".into()));
    assert_eq!(text("SELECT clean_text('  ')"), None);
    assert_eq!(text("SELECT clean_cmr('cas_number', 1, 'bad')"), None);
    assert_eq!(
        text("SELECT clean_color(1, '#ABCDEF')"),
        Some("#ABCDEF".into())
    );
    assert_eq!(
        integer("SELECT clean_number('storage_number_of_bag', 1, 2)"),
        Some(2)
    );
    assert_eq!(
        integer("SELECT clean_date('storage_exit_date', 1, 1, 2)"),
        None
    );
    assert_eq!(
        text("SELECT unnamed_product(13, 6)"),
        Some("UNNAMED 13".into())
    );
    assert_eq!(
        integer("SELECT unknown_producer_ref(13, 'bio', 3, 42)"),
        Some(42)
    );
}
