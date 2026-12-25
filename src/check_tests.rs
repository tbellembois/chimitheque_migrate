#![allow(clippy::unwrap_used)]

use crate::check::check_values;
use chimitheque_db::test_utils::init_test_with_fixture;

#[test]
fn check_values_accepts_valid_rows() {
    let db = init_test_with_fixture();

    // The base data and the fixture are valid and clean.
    assert_eq!(check_values(&db).unwrap(), Vec::<String>::new());
}

#[test]
fn check_values_reports_each_table() {
    let db = init_test_with_fixture();
    // Saved directly: chimitheque_back would refuse them, or clean them.
    db.execute_batch(
        "UPDATE cas_number SET cas_number_label = ' 7732-18-5 ' WHERE cas_number_label = '7732-18-5';
         UPDATE name SET name_label = 'ethyl alcohol' WHERE name_id = 7;
         UPDATE empirical_formula SET empirical_formula_label = 'OC3H6' WHERE empirical_formula_id = 4;
         UPDATE hazard_statement SET hazard_statement_cmr = 'bad codes' WHERE hazard_statement_reference = 'H350';
         UPDATE entity SET entity_description = ' ' WHERE entity_id = 4;
         UPDATE person SET person_email = upper(person_email) WHERE person_id = 6;
         UPDATE store_location SET store_location_color = 'red' WHERE store_location_id = 7;
         UPDATE product SET product_remark = ' a remark ' WHERE product_id = 1;
         UPDATE storage SET storage_quantity = -1 WHERE storage_id = 1;
         UPDATE borrowing SET borrowing_comment = '  ' WHERE borrowing_id = 1;",
    )
    .unwrap();

    let problems = check_values(&db).unwrap();

    for expected in [
        "cas_number ",
        "name 7: not clean",
        "empirical_formula 4: not clean",
        "hazard_statement ",
        "entity 4: not clean",
        "person 6: not clean",
        "store_location 7: store_location_color",
        "product 1: not clean",
        "storage 1: storage_quantity",
        "borrowing 1: not clean",
    ] {
        assert!(
            problems.iter().any(|problem| problem.starts_with(expected)),
            "{expected} in {problems:?}"
        );
    }
    assert_eq!(problems.len(), 10, "{problems:?}");
}

#[test]
fn check_values_reports_the_unit_types() {
    for sql in [
        // A quantity unit as the temperature unit of a product, or as the
        // concentration unit of a storage.
        "UPDATE product SET unit_temperature = (SELECT unit_id FROM unit WHERE unit_label = 'mL') WHERE product_id = 2",
        "UPDATE storage SET storage_concentration = 1, unit_concentration = (SELECT unit_id FROM unit WHERE unit_label = 'mL') WHERE storage_id = 1",
    ] {
        let db = init_test_with_fixture();
        db.execute_batch(sql).unwrap();

        assert_eq!(check_values(&db).unwrap().len(), 1, "{sql}");
    }
}
