#![allow(clippy::unwrap_used)]

use crate::rules::{RULES, broken_rules};
use chimitheque_db::test_utils::{init_test_with_fixture, profiles::*};

#[test]
fn the_fixture_breaks_no_rule() {
    let db = init_test_with_fixture();

    assert_eq!(broken_rules(&db).unwrap(), Vec::<&str>::new());
}

#[test]
fn broken_rules_finds_each_rule() {
    // One row breaking each rule of RULES, in its order, on the fixture.
    let breaks = [
        // Cabinet [CB], of Biology, in Room 101, of Chemistry.
        "UPDATE store_location SET store_location = 1 WHERE store_location_id = 6".to_string(),
        // Room 101 in its Shelf.
        "UPDATE store_location SET store_location = 3 WHERE store_location_id = 1".to_string(),
        // Storage 2, with history row 4, a history row of storage 1.
        "UPDATE storage SET storage = 1 WHERE storage_id = 2".to_string(),
        // History row 4 borrowed.
        format!(
            "INSERT INTO borrowing (person, borrower, storage) VALUES ({CHEMISTRY_USER}, {CHEMISTRY_USER}, 4)"
        ),
        format!("INSERT INTO personentities VALUES ({ADMIN}, 1)"),
        format!("INSERT INTO entitypeople VALUES (1, {ADMIN})"),
        format!("INSERT INTO permission VALUES ({ADMIN}, 'w', 'products', NULL)"),
        // Manager of Geology, of which they are not a member.
        format!("INSERT INTO entitypeople VALUES (4, {CHEMISTRY_USER})"),
        format!("INSERT INTO permission VALUES ({NEW_USER}, 'r', 'rproducts', NULL)"),
    ];
    assert_eq!(breaks.len(), RULES.len());
    for (sql, (rule, _)) in breaks.iter().zip(RULES) {
        let db = init_test_with_fixture();
        db.execute_batch(sql).unwrap();
        assert!(broken_rules(&db).unwrap().contains(&rule), "{sql}");
    }
}
