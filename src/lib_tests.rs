#![allow(clippy::unwrap_used)]

use crate::{migrate, problems};
use chimitheque_defines::UNITS;
use rusqlite::Connection;
use std::path::PathBuf;

fn init_test() {
    let _ = env_logger::builder().is_test(true).try_init();
}

/// A path for a test database, removed with its file.
struct TestPath(PathBuf);

impl TestPath {
    fn new(name: &str) -> Self {
        let path = std::env::temp_dir().join(format!(
            "chimitheque_migrate_{}_{name}.db",
            std::process::id()
        ));
        let _ = std::fs::remove_file(&path);
        TestPath(path)
    }

    fn as_str(&self) -> &str {
        self.0.to_str().unwrap()
    }
}

impl Drop for TestPath {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(&self.0);
    }
}

/// Creates a database of the previous version (shema-old.sql) at `path`,
/// with `data`.
fn previous_version(path: &TestPath, data: &str) {
    let old_db = Connection::open(path.as_str()).unwrap();
    // Its base data inserts the managers before the people: the previous
    // version did not enforce the foreign keys.
    old_db.execute("PRAGMA foreign_keys = OFF", []).unwrap();
    old_db
        .execute_batch(include_str!("resources/shema-old.sql"))
        .unwrap();
    old_db.execute_batch(data).unwrap();
}

/// Data of the previous version, on top of its base data (person 1, the
/// admin, manager and member of the sample entity 1):
/// - 2 manager of entity 2 and member of entity 3, 3 to 5 and 7 members, 6
///   manager of entity 3 with no entity, 8 with the email of 3 in another
///   case;
/// - permissions of each kind, on an entity or on all of them (-1);
/// - a unit added by hand (mmol), and one with no type (weird);
/// - products with temperatures, a producer reference or a number per
///   carton, and storages with quantities and concentrations;
/// - values without unit: a product temperature and concentration (6), a
///   storage quantity and concentration (8), and a storage quantity in the
///   unit with no type (6);
/// - units of another type: a quantity unit as a product temperature unit
///   (7), a concentration unit as a storage quantity unit (9);
/// - 9 with an email to trim and lowercase;
/// - store locations in another entity than their parent (3), inside
///   themselves (4 and 5), and in a parent of their entity (6);
/// - a history row of a history row (11), and the borrowing of a history
///   row (10);
/// - labels to trim, merged with the ones of the same label once trimmed:
///   tags 900 to 902, producer 901 and its reference 2, names 4 and 5 (in
///   lowercase, uppercased), CAS numbers 90001 and 90002 (their CMR codes
///   combined), hazard statement 90001 (the label of 90000 kept); or given
///   their id as suffix: entity 4. Products 8 to 10 and storage 12 use them;
/// - invalid formats: CAS number 90003 and hazard statement 90002 (not
///   copied, products 10 and 8 lose them), the CMR codes of CAS number
///   90004 and the color of store location 2 (NULL);
/// - invalid check digits, or all zeros: CAS numbers 90005 and 90006, CE
///   numbers 2 and 3 (not copied, products 11, 12, 9 and 10 lose them); CE
///   number 1 is valid (product 8);
/// - empty required names: entity 5 and store location 7 (their id as
///   placeholder), name 6 of product 13 (named "UNNAMED 13", its synonym
///   6 dropped), the label of hazard statement 90003 (not copied);
/// - empirical formulas 900 and 901, the same once sorted: merged
///   (products 14 and 15);
/// - product 13, biological, whose producer reference 3 has an empty
///   label: given the unknown one;
/// - invalid numbers: the temperature (a text) and the number per carton
///   (negative) of product 14, a chemical then; the quantity of storage
///   13 (negative, dropped with its unit), its number of bags of 0 (none),
///   and its exit date before its entry date.
const PREVIOUS_VERSION_DATA: &str = "
    INSERT INTO entity VALUES (2, 'B', NULL), (3, 'C', NULL), (4, ' B', NULL);
    INSERT INTO person VALUES
        (2, 'manager@x', 'p', 'k'), (3, 'user@x', 'p', 'k'), (4, 'reader@x', 'p', 'k'),
        (5, 'editor@x', 'p', 'k'), (6, 'orphan@x', 'p', 'k'), (7, 'multi@x', 'p', 'k'),
        (8, 'User@X', 'p', 'k'), (9, ' Spaced@X ', 'p', 'k');
    INSERT INTO personentities VALUES (2, 2), (2, 3), (3, 2), (4, 2), (4, 3), (5, 2), (7, 2), (7, 3);
    INSERT INTO entitypeople VALUES (2, 2), (3, 6);
    INSERT INTO permission (person, permission_perm_name, permission_item_name, permission_entity_id) VALUES
        (2, 'all', 'all', 2), (2, 'w', 'storages', 3), (2, 'r', 'products', -1),
        (3, 'r', 'products', -1), (3, 'r', 'entities', 2), (3, 'w', 'storages', 2),
        (3, 'r', 'storages', 2), (3, 'w', 'storages', 3), (3, 'r', 'people', 2),
        (4, 'r', 'storages', -1), (4, 'r', 'products', -1),
        (5, 'w', 'products', -1), (5, 'n', 'storages', 2), (5, 'b', 'storages', 2),
        (6, 'w', 'products', -1), (6, 'r', 'storages', -1),
        (7, 'all', 'all', 3), (7, 'r', 'rproducts', -1), (7, 'r', 'products', -1),
        (8, 'r', 'products', -1);
    INSERT INTO unit (unit_id, unit_label, unit_multiplier, unit_type, unit) VALUES
        (23, 'mmol', 1, 'quantity', NULL), (24, 'weird', 1, NULL, NULL);
    INSERT INTO name (name_id, name_label) VALUES (1, 'WATER'), (2, 'ETHANOL'), (3, 'SALT'), (4, ' WATER'), (5, 'salt ');
    INSERT INTO producer (producer_id, producer_label) VALUES (900, 'P'), (901, ' P');
    INSERT INTO producerref (producerref_id, producerref_label, producer) VALUES (1, 'REF', 900), (2, 'REF ', 901);
    INSERT INTO supplier (supplier_id, supplier_label) VALUES (900, 'S'), (901, 'S ');
    INSERT INTO tag (tag_id, tag_label) VALUES (900, 'solvent'), (901, ' solvent '), (902, 'solvent ');
    INSERT INTO casnumber (casnumber_id, casnumber_label, casnumber_cmr) VALUES
        (90000, '999-99-5', 'C1A'), (90001, ' 999-99-5', 'M2'), (90002, '999-99-5 ', 'C1A'),
        (90003, 'not a CAS', NULL), (90004, '888-88-0', 'bad codes'), (90005, '999-99-1', NULL),
        (90006, '00-00-0', NULL);
    INSERT INTO cenumber (cenumber_id, cenumber_label) VALUES
        (1, '200-578-6'), (2, '200-578-5'), (3, '000-000-0');
    INSERT INTO product (product_id, person, name, producerref, casnumber, cenumber) VALUES
        (8, 1, 4, 2, 90002, 1), (9, 1, 1, NULL, 90001, 2), (10, 1, 2, NULL, 90003, 3);
    INSERT INTO product (product_id, person, name, casnumber) VALUES (11, 1, 3, 90005), (12, 1, 3, 90006);
    INSERT INTO hazardstatement (hazardstatement_id, hazardstatement_label, hazardstatement_reference, hazardstatement_cmr) VALUES
        (90000, 'First label', 'H999', 'C1A'), (90001, 'Second label', ' H999', 'R2'),
        (90002, 'Invalid', 'not an H', NULL);
    INSERT INTO producthazardstatements (producthazardstatements_product_id, producthazardstatements_hazardstatement_id) VALUES
        (8, 90001), (8, 90002), (9, 90000);
    INSERT INTO producttags (producttags_product_id, producttags_tag_id) VALUES
        (8, 900), (8, 901), (9, 902);
    INSERT INTO product (product_id, person, name, product_temperature, unit_temperature) VALUES
        (1, 1, 1, 20, 13), (2, 1, 2, 300, 11), (3, 1, 3, NULL, NULL);
    INSERT INTO product (product_id, person, name, product_temperature, product_concentration) VALUES
        (6, 1, 3, 4, 70);
    INSERT INTO product (product_id, person, name, product_temperature, unit_temperature) VALUES
        (7, 1, 1, 5, 1);
    INSERT INTO product (product_id, person, name, producerref) VALUES (4, 1, 1, 1);
    INSERT INTO product (product_id, person, name, product_number_per_carton) VALUES (5, 1, 2, 10);
    INSERT INTO storelocation (storelocation_id, storelocation_name, entity, storelocation_canstore, storelocation_fullpath)
        VALUES (1, 'Shelf', 2, 1, 'Shelf'), (2, 'Room', 2, 0, 'Room');
    INSERT INTO storelocation (storelocation_id, storelocation_name, entity, storelocation_canstore, storelocation_fullpath, storelocation)
        VALUES (3, 'Other', 3, 1, 'Shelf/Other', 1), (4, 'Loop A', 2, 1, 'Loop A', 5),
               (5, 'Loop B', 2, 1, 'Loop B', 4), (6, ' Box ', 2, 1, 'Shelf/Box', 1);
    UPDATE storelocation SET storelocation_color = '#00FF00' WHERE storelocation_id = 1;
    UPDATE storelocation SET storelocation_color = 'red' WHERE storelocation_id = 2;
    INSERT INTO storage (storage_id, storage_creationdate, storage_modificationdate, storage_entrydate,
                         person, product, storelocation, storage_quantity, unit_quantity,
                         storage_concentration, unit_concentration, storage_archive, storage_todestroy, storage_barecode) VALUES
        (1, '2024-01-01', '2024-01-01', '2024-01-01', 2, 1, 1, 1, 1, NULL, NULL, 0, 0, 'A1.1'),
        (2, '2024-01-01', '2024-01-01', '2024-01-01', 2, 2, 1, 500, 2, 5, 16, 0, 0, 'A2.1'),
        (3, '2024-01-01', '2024-01-01', '2024-01-01', 2, 2, 1, 2, 4, 10, 19, 0, 0, 'A2.2'),
        (4, '2024-01-01', '2024-01-01', '2024-01-01', 2, 3, 1, 5, 9, 2, 15, 0, 0, 'A3.1'),
        (5, '2024-01-01', '2024-01-01', '2024-01-01', 2, 3, 1, 3, 23, NULL, NULL, 0, 0, 'A3.2'),
        (6, '2024-01-01', '2024-01-01', '2024-01-01', 2, 3, 1, 3, 24, NULL, NULL, 0, 0, 'A3.3'),
        (7, '2024-01-01', '2024-01-01', '2024-01-01', 2, 3, 2, 1, 1, NULL, NULL, 0, 0, 'R3.1'),
        (8, '2024-01-01', '2024-01-01', '2024-01-01', 2, 3, 1, 4, NULL, 1, NULL, 0, 0, 'A3.4'),
        (9, '2024-01-01', '2024-01-01', '2024-01-01', 2, 3, 1, 2, 14, NULL, NULL, 0, 0, 'A3.5');
    INSERT INTO storage (storage_id, storage_creationdate, storage_modificationdate, person, product,
                         storelocation, storage_archive, storage_todestroy, storage) VALUES
        (10, '2024-01-01', '2024-01-01', 2, 1, 1, 0, 0, 1),
        (11, '2024-01-01', '2024-01-01', 2, 1, 1, 0, 0, 10);
    INSERT INTO storage (storage_id, storage_creationdate, storage_modificationdate, person, product,
                         storelocation, storage_archive, storage_todestroy, supplier) VALUES
        (12, '2024-01-01', '2024-01-01', 2, 1, 1, 0, 0, 901);
    UPDATE storage SET storage_comment = ' to check ', storage_reference = '  ' WHERE storage_id = 12;
    INSERT INTO borrowing (borrowing_id, person, borrower, storage) VALUES (1, 2, 3, 1), (2, 2, 3, 10);
    INSERT INTO entity VALUES (5, '  ', NULL);
    INSERT INTO storelocation (storelocation_id, storelocation_name, entity, storelocation_canstore, storelocation_fullpath)
        VALUES (7, '', 2, 1, '');
    INSERT INTO name (name_id, name_label) VALUES (6, '  ');
    INSERT INTO producerref (producerref_id, producerref_label, producer) VALUES (3, '  ', 900);
    INSERT INTO empiricalformula (empiricalformula_id, empiricalformula_label) VALUES (900, 'C3H6O'), (901, 'OC3H6');
    INSERT INTO hazardstatement (hazardstatement_id, hazardstatement_label, hazardstatement_reference) VALUES (90003, '  ', 'H300');
    INSERT INTO product (product_id, person, name, producerref) VALUES (13, 1, 6, 3);
    INSERT INTO productsynonyms (productsynonyms_product_id, productsynonyms_name_id) VALUES (13, 1), (13, 6);
    INSERT INTO product (product_id, person, name, empiricalformula, product_temperature, product_number_per_carton) VALUES
        (14, 1, 1, 901, 'abc', -2);
    INSERT INTO product (product_id, person, name, empiricalformula) VALUES (15, 1, 2, 900);
    INSERT INTO storage (storage_id, storage_creationdate, storage_modificationdate, storage_entrydate, storage_exitdate,
                         person, product, storelocation, storage_quantity, unit_quantity, storage_number_of_bag,
                         storage_archive, storage_todestroy) VALUES
        (13, '2024-01-01', '2024-01-01', '2024-02-01', '2024-01-01', 2, 1, 1, -1, 1, 0, 0, 0);
";

#[test]
fn migration_converts_the_previous_version() {
    init_test();
    let old_path = TestPath::new("converts_old");
    let new_path = TestPath::new("converts_new");
    previous_version(&old_path, PREVIOUS_VERSION_DATA);

    migrate(old_path.as_str(), new_path.as_str()).unwrap();

    let db = Connection::open(new_path.as_str()).unwrap();
    let rows = |sql: &str| -> Vec<String> {
        db.prepare(sql)
            .unwrap()
            .query_map([], |row| row.get(0))
            .unwrap()
            .collect::<Result<_, _>>()
            .unwrap()
    };

    // Admins: all on all the entities.
    assert_eq!(rows("SELECT admin_person_id || '' FROM admin"), ["1"]);

    // The permissions of the members, on their entities: none for the
    // admin and the person with no entity; the manager only on the
    // storages of the entity they do not manage.
    assert_eq!(
        rows(
            "SELECT person || ' ' || permission_name || ' ' || permission_item || ' ' || IFNULL(permission_entity, '-')
             FROM permission ORDER BY 1"
        ),
        [
            // Not all on entity 2, they manage, nor on the products.
            "2 w storages 3",
            // w over r; not on entity 3, of which 3 is not a member.
            "3 w storages 2",
            // On all the entities: on each of their entities.
            "4 r storages 2",
            "4 r storages 3",
            // Writing the products read the restricted products too.
            "5 r rproducts -",
            "5 w products -",
            // all on all of entity 3.
            "7 r rproducts -",
            "7 w products -",
            "7 w storages 3",
        ]
    );

    // The units of a new database, the item unit included, and the unit
    // added by hand.
    assert_eq!(
        rows("SELECT COUNT(*) || '' FROM unit"),
        [(UNITS.len() + 1).to_string()]
    );
    assert_eq!(
        rows("SELECT unit_label || ' ' || unit_type FROM unit WHERE unit_id > 25"),
        ["mmol quantity"]
    );

    // The products, with their type and the new units of their temperature
    // and concentration: a value without unit gets °C or %.
    assert_eq!(
        rows(
            "SELECT product_id || ' ' || product_type || ' ' || IFNULL(t.unit_label, '-')
                || ' ' || IFNULL(c.unit_label, '-')
             FROM product
             LEFT JOIN unit t ON t.unit_id = unit_temperature
             LEFT JOIN unit c ON c.unit_id = unit_concentration
             ORDER BY product_id"
        ),
        [
            "1 chem °C -",
            "2 chem K -",
            "3 chem - -",
            "4 bio - -",
            "5 cons - -",
            "6 chem °C %",
            // A quantity unit as temperature unit: °C.
            "7 chem °C -",
            "8 bio - -",
            "9 chem - -",
            "10 chem - -",
            "11 chem - -",
            "12 chem - -",
            "13 bio - -",
            // Its temperature and number per carton dropped.
            "14 chem - -",
            "15 chem - -"
        ]
    );

    // The consumable without producer reference is given the "unknown" one,
    // of an "unknown" producer; the other products keep theirs.
    assert_eq!(
        rows(
            "SELECT product_id || ' ' || IFNULL(producer_ref_label || ' of ' || producer_label, '-')
             FROM product
             LEFT JOIN producer_ref ON producer_ref_id = product.producer_ref
             LEFT JOIN producer ON producer.producer_id = producer_ref.producer
             ORDER BY product_id"
        ),
        [
            "1 -", "2 -", "3 -", "4 REF of P", "5 unknown of unknown", "6 -", "7 -",
            // The merged reference of the merged producer.
            "8 REF of P", "9 -", "10 -", "11 -", "12 -",
            // Its reference not copied: the unknown one.
            "13 unknown of unknown", "14 -", "15 -"
        ]
    );

    // The storages, with the new units; a quantity without unit, or in the
    // unit with no type, is a number of items, a concentration without
    // unit is in %.
    assert_eq!(
        rows(
            "SELECT storage_id || ' ' || IFNULL(q.unit_label, '-') || ' ' || IFNULL(c.unit_label, '-')
             FROM storage
             LEFT JOIN unit q ON q.unit_id = unit_quantity
             LEFT JOIN unit c ON c.unit_id = unit_concentration
             ORDER BY storage_id"
        ),
        [
            "1 L -",
            "2 mL mM",
            "3 kg mg/L",
            "4 dm µM",
            "5 mmol -",
            "6 item -",
            // In a store location that can not store: kept.
            "7 L -",
            "8 item %",
            // A concentration unit as quantity unit: a number of items.
            "9 item -",
            "10 - -",
            "11 - -",
            "12 - -",
            // Its quantity dropped, with its unit.
            "13 - -"
        ]
    );

    // A history row of a history row belongs to the current storage of the
    // latter; the borrowing of a history row is dropped.
    assert_eq!(
        rows(
            "SELECT storage_id || ' ' || storage FROM storage WHERE storage IS NOT NULL ORDER BY 1"
        ),
        ["10 1", "11 1"]
    );
    assert_eq!(rows("SELECT storage || '' FROM borrowing"), ["1"]);

    // A store location in another entity than its parent, or inside itself,
    // loses its parent.
    assert_eq!(
        rows(
            "SELECT store_location_id || ' ' || IFNULL(store_location, '-') FROM store_location
             ORDER BY store_location_id"
        ),
        ["1 -", "2 -", "3 -", "4 -", "5 -", "6 1", "7 -"]
    );

    // The labels are trimmed; the rows of the same label once trimmed are
    // merged, and their references follow; a CAS number of another CMR, or
    // an entity, gets its id as suffix.
    assert_eq!(
        rows("SELECT tag_id || ' ' || tag_label FROM tag WHERE tag_id >= 900"),
        ["900 solvent"]
    );
    assert_eq!(
        rows(
            "SELECT producttags_product_id || ' ' || producttags_tag_id FROM producttags ORDER BY 1"
        ),
        ["8 900", "9 900"]
    );
    assert_eq!(
        rows(
            "SELECT producer_id || ' ' || producer_label FROM producer WHERE producer_id >= 900 AND producer_label <> 'unknown'"
        ),
        ["900 P"]
    );
    assert_eq!(
        rows("SELECT producer_ref_id || '' FROM producer_ref WHERE producer_ref_label = 'REF'"),
        ["1"]
    );
    assert_eq!(
        rows("SELECT supplier_id || ' ' || supplier_label FROM supplier WHERE supplier_id >= 900"),
        ["900 S"]
    );
    assert_eq!(
        rows("SELECT supplier || '' FROM storage WHERE storage_id = 12"),
        ["900"]
    );
    // The optional texts are trimmed; an empty one is NULL.
    assert_eq!(
        rows(
            "SELECT storage_comment || ' ' || IFNULL(storage_reference, '-') FROM storage
             WHERE storage_id = 12"
        ),
        ["to check -"]
    );
    assert_eq!(
        rows("SELECT name_id || ' ' || name_label FROM name ORDER BY name_id"),
        ["1 WATER", "2 ETHANOL", "3 SALT", "4 UNNAMED 13"]
    );
    assert_eq!(
        rows(
            "SELECT product_id || ' ' || name || ' ' || IFNULL(cas_number_label, '-')
                || ' ' || IFNULL(ce_number_label, '-')
             FROM product
             LEFT JOIN cas_number ON cas_number_id = cas_number
             LEFT JOIN ce_number ON ce_number_id = ce_number
             WHERE product_id BETWEEN 8 AND 12 ORDER BY product_id"
        ),
        [
            "8 1 999-99-5 200-578-6",
            "9 1 999-99-5 -",
            "10 2 - -",
            "11 3 - -",
            "12 3 - -"
        ]
    );

    // A CAS number or a hazard statement merged gets the CMR codes of its
    // rows; an invalid format is not copied, invalid CMR codes are NULL.
    assert_eq!(
        rows(
            "SELECT cas_number_id || ' ' || IFNULL(cas_number_cmr, '-') FROM cas_number
             WHERE cas_number_id >= 90000 ORDER BY 1"
        ),
        ["90000 C1A M2", "90004 -"]
    );
    assert_eq!(
        rows(
            "SELECT hazard_statement_id || ' ' || hazard_statement_reference || ' ' || hazard_statement_label
                || ' ' || hazard_statement_cmr
             FROM hazard_statement WHERE hazard_statement_id >= 90000"
        ),
        ["90000 H999 First label C1A R2"]
    );
    assert_eq!(
        rows(
            "SELECT producthazardstatements_product_id || ' ' || producthazardstatements_hazard_statement_id
             FROM producthazardstatements WHERE producthazardstatements_hazard_statement_id >= 90000
             ORDER BY 1"
        ),
        ["8 90000", "9 90000"]
    );
    assert_eq!(
        rows(
            "SELECT store_location_id || ' ' || IFNULL(store_location_color, '-') FROM store_location
             WHERE store_location_id IN (1, 2) ORDER BY 1"
        ),
        ["1 #00FF00", "2 -"]
    );
    assert_eq!(
        rows("SELECT entity_name FROM entity WHERE entity_id IN (2, 4) ORDER BY entity_id"),
        ["B", "B_4"]
    );
    assert_eq!(
        rows("SELECT store_location_name FROM store_location WHERE store_location_id = 6"),
        ["Box"]
    );

    // The memberships and managers are kept, but the ones of the admin; a
    // manager is a member of the entity they manage. The emails are
    // trimmed and lowercased, the person of the lowest id keeps an email
    // shared.
    assert_eq!(
        rows(
            "SELECT personentities_person_id || ' ' || personentities_entity_id FROM personentities
             WHERE personentities_person_id IN (1, 6)"
        ),
        ["6 3"]
    );
    assert_eq!(rows("SELECT COUNT(*) || '' FROM personentities"), ["9"]);
    assert_eq!(
        rows(
            "SELECT entitypeople_person_id || ' ' || entitypeople_entity_id FROM entitypeople ORDER BY 1"
        ),
        ["2 2", "6 3"]
    );
    assert_eq!(
        rows("SELECT person_email FROM person WHERE person_id IN (3, 8, 9) ORDER BY person_id"),
        ["user@x", "user+8@x", "spaced@x"]
    );

    // Empty required names: the id as placeholder, or "UNNAMED <id>" for a
    // product; the synonym of an invalid name is dropped.
    assert_eq!(
        rows("SELECT entity_name FROM entity WHERE entity_id = 5"),
        ["5"]
    );
    assert_eq!(
        rows("SELECT store_location_name FROM store_location WHERE store_location_id = 7"),
        ["7"]
    );
    assert_eq!(
        rows(
            "SELECT name_label FROM product JOIN name ON name_id = product.name WHERE product_id = 13"
        ),
        ["UNNAMED 13"]
    );
    assert_eq!(
        rows(
            "SELECT productsynonyms_name_id || '' FROM productsynonyms WHERE productsynonyms_product_id = 13"
        ),
        ["1"]
    );
    assert_eq!(
        rows(
            "SELECT COUNT(*) || '' FROM hazard_statement WHERE hazard_statement_reference = 'H300'"
        ),
        ["0"]
    );

    // The empirical formulas, sorted, merged.
    assert_eq!(
        rows(
            "SELECT product_id || ' ' || empirical_formula_id || ' ' || empirical_formula_label FROM product
             JOIN empirical_formula ON empirical_formula_id = empirical_formula
             WHERE product_id IN (14, 15) ORDER BY product_id"
        ),
        ["14 900 C3H6O", "15 900 C3H6O"]
    );

    // The invalid numbers and dates are dropped; a number of bags of 0 is none.
    assert_eq!(
        rows(
            "SELECT IFNULL(storage_quantity, '-') || ' ' || IFNULL(storage_number_of_bag, '-')
                || ' ' || IFNULL(storage_exit_date, '-') || ' ' || storage_entry_date
             FROM storage WHERE storage_id = 13"
        ),
        ["- - - 1706745600"]
    );
    assert_eq!(
        rows(
            "SELECT IFNULL(product_temperature, '-') || ' ' || IFNULL(product_number_per_carton, '-')
             FROM product WHERE product_id = 14"
        ),
        ["- -"]
    );

    assert_eq!(
        rows("SELECT user_version || '' FROM pragma_user_version"),
        ["10"]
    );

    // 194-55-6, of the base data of the previous version, has an invalid
    // check digit: not copied.
    assert_eq!(
        rows("SELECT COUNT(*) || '' FROM cas_number WHERE cas_number_label = '194-55-6'"),
        ["0"]
    );

    // Checked by the migration: the values, the rules across rows and the
    // foreign keys.
    assert_eq!(problems(&db).unwrap(), Vec::<String>::new());
}

#[test]
fn migration_fails_on_invalid_emails() {
    init_test();
    let old_path = TestPath::new("emails_old");
    let new_path = TestPath::new("emails_new");
    previous_version(
        &old_path,
        "INSERT INTO person VALUES (2, 'not an email', 'p', 'k'), (3, ' ', 'p', 'k'), (4, 'ok@x', 'p', 'k');",
    );

    let err = migrate(old_path.as_str(), new_path.as_str())
        .unwrap_err()
        .to_string();

    // Each invalid email listed, and nothing created.
    assert!(err.contains("person 2 'not an email'"), "{err}");
    assert!(err.contains("person 3 ' '"), "{err}");
    assert!(!err.contains("person 4"), "{err}");
    assert!(!new_path.0.exists());
}

#[test]
fn migration_refuses_an_existing_database() {
    init_test();
    let old_path = TestPath::new("existing_old");
    let new_path = TestPath::new("existing_new");
    previous_version(&old_path, "");
    std::fs::write(&new_path.0, "kept").unwrap();

    assert!(migrate(old_path.as_str(), new_path.as_str()).is_err());
    assert_eq!(std::fs::read_to_string(&new_path.0).unwrap(), "kept");
}

#[test]
fn migration_writes_nothing_if_a_check_fails() {
    init_test();
    let old_path = TestPath::new("check_old");
    let new_path = TestPath::new("check_new");
    // A bookmark of a product that does not exist: the previous version did
    // not enforce the foreign keys.
    previous_version(
        &old_path,
        "INSERT INTO bookmark (bookmark_id, person, product) VALUES (1, 1, 999);",
    );

    let err = migrate(old_path.as_str(), new_path.as_str())
        .unwrap_err()
        .to_string();

    assert!(err.contains("broken foreign key: bookmark"), "{err}");
    assert!(!new_path.0.exists());
}
