use chimitheque_types::{
    borrowing::Borrowing,
    casnumber::CasNumber,
    category::Category,
    cenumber::CeNumber,
    classofcompound::ClassOfCompound,
    empiricalformula::EmpiricalFormula,
    entity::Entity,
    error::{ParseError, ValidationError},
    hazardstatement::HazardStatement,
    linearformula::LinearFormula,
    name::Name,
    permission::Permission,
    person::Person,
    physicalstate::PhysicalState,
    precautionarystatement::PrecautionaryStatement,
    producer::Producer,
    producerref::ProducerRef,
    product::Product,
    signalword::SignalWord,
    storage::Storage,
    storelocation::StoreLocation,
    supplier::Supplier,
    supplierref::SupplierRef,
    symbol::Symbol,
    tag::Tag,
    unit::Unit,
    unittype::UnitType,
};
use chrono::{DateTime, Utc};
use log::debug;
use rusqlite::{
    Connection, Row,
    types::{Type, Value},
};
use std::collections::HashMap;
use std::str::FromStr;

/// Checks the values of the stored rows with the rules of
/// `chimitheque_types`, and returns the problems found, one per row.
///
/// Each type of `chimitheque_types` stored in a table is checked: the
/// references (CAS and CE numbers, names, formulas, categories, classes of
/// compounds, physical states, signal words, symbols, tags, hazard and
/// precautionary statements, producers and suppliers and their references,
/// units), the people and their permissions, the entities, the store
/// locations, the products (with the types of their units), the storages
/// (with the types of their units) and the borrowings. A row is a problem if
/// it is invalid, or if its values are not the ones the backend would save,
/// e.g. a label not trimmed.
///
/// The rules across rows are checked by `chimitheque_db::test_utils::RULES`.
pub fn check_values(
    db: &Connection,
) -> Result<Vec<String>, Box<dyn std::error::Error + Send + Sync>> {
    let mut problems = Vec::new();

    check_references(db, &mut problems)?;
    check_people(db, &mut problems)?;
    check_products_and_storages(db, &mut problems)?;

    Ok(problems)
}

/// Checks the references: CAS and CE numbers, names, formulas, categories,
/// classes of compounds, physical states, signal words, symbols, tags,
/// producers, suppliers, hazard and precautionary statements, producer and
/// supplier references, and units.
fn check_references(
    db: &Connection,
    problems: &mut Vec<String>,
) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    check_table(db, problems, CasNumber::sanitize_and_validate)?;
    check_table(db, problems, CeNumber::sanitize_and_validate)?;
    check_table(db, problems, Name::sanitize_and_validate)?;
    check_table(db, problems, EmpiricalFormula::sanitize_and_validate)?;
    check_table(db, problems, LinearFormula::sanitize_and_validate)?;
    check_table(db, problems, Category::sanitize_and_validate)?;
    check_table(db, problems, ClassOfCompound::sanitize_and_validate)?;
    check_table(db, problems, PhysicalState::sanitize_and_validate)?;
    check_table(db, problems, SignalWord::sanitize_and_validate)?;
    check_table(db, problems, Symbol::sanitize_and_validate)?;
    check_table(db, problems, Tag::sanitize_and_validate)?;
    check_table(db, problems, Producer::sanitize_and_validate)?;
    check_table(db, problems, Supplier::sanitize_and_validate)?;
    check_table(db, problems, HazardStatement::sanitize_and_validate)?;
    check_table(db, problems, PrecautionaryStatement::sanitize_and_validate)?;
    check_table(db, problems, ProducerRef::sanitize_and_validate)?;
    check_table(db, problems, SupplierRef::sanitize_and_validate)?;
    check_table(db, problems, Unit::sanitize_and_validate)?;

    Ok(())
}

/// Checks the entities, the people and the permissions.
fn check_people(
    db: &Connection,
    problems: &mut Vec<String>,
) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    check_table(db, problems, Entity::sanitize_and_validate)?;
    check_table(db, problems, Person::sanitize_and_validate)?;
    check_table(db, problems, |permission: &mut Permission| {
        permission.validate()
    })?;

    Ok(())
}

/// Checks the store locations, the products, the storages and the
/// borrowings. The units of the products and the storages must be of the
/// expected type.
fn check_products_and_storages(
    db: &Connection,
    problems: &mut Vec<String>,
) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    // The types of the units, for the units of the products and the storages.
    let unit_types: HashMap<u64, UnitType> = db
        .prepare("SELECT unit_id, unit_type FROM unit")?
        .query_map([], |row| Ok((row.get(0)?, parsed(row, 1)?)))?
        .collect::<Result<_, _>>()?;

    check_table(db, problems, StoreLocation::sanitize_and_validate)?;

    // The related rows of a product (name, CAS number, producer reference…)
    // have an id: they are checked in their own table.
    check_table(db, problems, |product: &mut Product| {
        product.sanitize_and_validate()?;
        product.validate_unit_types(|unit_id| unit_types.get(&unit_id).copied())
    })?;

    // The supplier of a storage has an id: it is checked in its own table, and
    // the borrowings below.
    check_table(db, problems, |storage: &mut Storage| {
        storage.sanitize_and_validate()?;
        storage.validate_unit_types(|unit_id| unit_types.get(&unit_id).copied())
    })?;

    check_table(db, problems, Borrowing::sanitize_and_validate)?;

    Ok(())
}

// How each table is read, and the helpers of the steps above: `check_table`
// reads the rows of a table into its `chimitheque_types` type (see
// `TableRow`) and checks them; `with_id`, `unit`, `date` and `parsed` read the
// columns.

/// A `chimitheque_types` type stored in a table, checked by
/// [`check_table`]: how its rows are read, and the columns its
/// `sanitize_and_validate` can change.
trait TableRow: Clone + std::fmt::Debug {
    /// The table.
    const TABLE: &'static str;
    /// The columns read by [`TableRow::from_row`], the id first.
    const SELECT: &'static str;
    /// The columns `sanitize_and_validate` can change, in the order of
    /// [`TableRow::written_values`].
    const WRITTEN: &'static [&'static str];

    /// Reads a row of the [`TableRow::SELECT`] columns.
    fn from_row(row: &Row) -> rusqlite::Result<Self>;

    /// The values of the [`TableRow::WRITTEN`] columns.
    fn written_values(&self) -> Vec<Value>;
}

/// Implements [`TableRow`] for a table with an id and a single label.
macro_rules! label_table_row {
    ($type:ident, $table:literal, $id:ident, $label:ident) => {
        impl TableRow for $type {
            const TABLE: &'static str = $table;
            const SELECT: &'static str = concat!(stringify!($id), ", ", stringify!($label));
            const WRITTEN: &'static [&'static str] = &[stringify!($label)];

            fn from_row(row: &Row) -> rusqlite::Result<Self> {
                Ok($type {
                    $id: Some(row.get(0)?),
                    $label: row.get(1)?,
                    ..Default::default()
                })
            }

            fn written_values(&self) -> Vec<Value> {
                vec![Value::from(self.$label.clone())]
            }
        }
    };
}

label_table_row!(CeNumber, "ce_number", ce_number_id, ce_number_label);
label_table_row!(Name, "name", name_id, name_label);
label_table_row!(
    EmpiricalFormula,
    "empirical_formula",
    empirical_formula_id,
    empirical_formula_label
);
label_table_row!(
    LinearFormula,
    "linear_formula",
    linear_formula_id,
    linear_formula_label
);
label_table_row!(Category, "category", category_id, category_label);
label_table_row!(
    ClassOfCompound,
    "class_of_compound",
    class_of_compound_id,
    class_of_compound_label
);
label_table_row!(
    PhysicalState,
    "physical_state",
    physical_state_id,
    physical_state_label
);
label_table_row!(SignalWord, "signal_word", signal_word_id, signal_word_label);
label_table_row!(Symbol, "symbol", symbol_id, symbol_label);
label_table_row!(Tag, "tag", tag_id, tag_label);
label_table_row!(Producer, "producer", producer_id, producer_label);
label_table_row!(Supplier, "supplier", supplier_id, supplier_label);

impl TableRow for CasNumber {
    const TABLE: &'static str = "cas_number";
    const SELECT: &'static str = "cas_number_id, cas_number_label, cas_number_cmr";
    const WRITTEN: &'static [&'static str] = &["cas_number_label", "cas_number_cmr"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(CasNumber {
            cas_number_id: Some(row.get(0)?),
            cas_number_label: row.get(1)?,
            cas_number_cmr: row.get(2)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![
            Value::from(self.cas_number_label.clone()),
            Value::from(self.cas_number_cmr.clone()),
        ]
    }
}

impl TableRow for HazardStatement {
    const TABLE: &'static str = "hazard_statement";
    const SELECT: &'static str = "hazard_statement_id, hazard_statement_label, \
                                  hazard_statement_reference, hazard_statement_cmr";
    const WRITTEN: &'static [&'static str] = &[
        "hazard_statement_label",
        "hazard_statement_reference",
        "hazard_statement_cmr",
    ];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(HazardStatement {
            hazard_statement_id: Some(row.get(0)?),
            hazard_statement_label: row.get(1)?,
            hazard_statement_reference: row.get(2)?,
            hazard_statement_cmr: row.get(3)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![
            Value::from(self.hazard_statement_label.clone()),
            Value::from(self.hazard_statement_reference.clone()),
            Value::from(self.hazard_statement_cmr.clone()),
        ]
    }
}

impl TableRow for PrecautionaryStatement {
    const TABLE: &'static str = "precautionary_statement";
    const SELECT: &'static str = "precautionary_statement_id, precautionary_statement_label, \
                                  precautionary_statement_reference";
    const WRITTEN: &'static [&'static str] = &[
        "precautionary_statement_label",
        "precautionary_statement_reference",
    ];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(PrecautionaryStatement {
            precautionary_statement_id: Some(row.get(0)?),
            precautionary_statement_label: row.get(1)?,
            precautionary_statement_reference: row.get(2)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![
            Value::from(self.precautionary_statement_label.clone()),
            Value::from(self.precautionary_statement_reference.clone()),
        ]
    }
}

impl TableRow for ProducerRef {
    const TABLE: &'static str = "producer_ref";
    const SELECT: &'static str = "producer_ref_id, producer_ref_label, producer";
    const WRITTEN: &'static [&'static str] = &["producer_ref_label"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(ProducerRef {
            producer_ref_id: Some(row.get(0)?),
            producer_ref_label: row.get(1)?,
            producer: Producer {
                producer_id: Some(row.get(2)?),
                ..Default::default()
            },
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![Value::from(self.producer_ref_label.clone())]
    }
}

impl TableRow for SupplierRef {
    const TABLE: &'static str = "supplier_ref";
    const SELECT: &'static str = "supplier_ref_id, supplier_ref_label, supplier";
    const WRITTEN: &'static [&'static str] = &["supplier_ref_label"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(SupplierRef {
            supplier_ref_id: Some(row.get(0)?),
            supplier_ref_label: row.get(1)?,
            supplier: Supplier {
                supplier_id: Some(row.get(2)?),
                ..Default::default()
            },
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![Value::from(self.supplier_ref_label.clone())]
    }
}

impl TableRow for Unit {
    const TABLE: &'static str = "unit";
    const SELECT: &'static str = "unit_id, unit_label, unit_multiplier";
    const WRITTEN: &'static [&'static str] = &["unit_label"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(Unit {
            unit_id: Some(row.get(0)?),
            unit_label: row.get(1)?,
            unit_multiplier: row.get(2)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![Value::from(self.unit_label.clone())]
    }
}

impl TableRow for Entity {
    const TABLE: &'static str = "entity";
    const SELECT: &'static str = "entity_id, entity_name, entity_description";
    const WRITTEN: &'static [&'static str] = &["entity_name", "entity_description"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(Entity {
            entity_id: Some(row.get(0)?),
            entity_name: row.get(1)?,
            entity_description: row.get(2)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![
            Value::from(self.entity_name.clone()),
            Value::from(self.entity_description.clone()),
        ]
    }
}

impl TableRow for Person {
    const TABLE: &'static str = "person";
    const SELECT: &'static str = "person_id, person_email";
    const WRITTEN: &'static [&'static str] = &["person_email"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(Person {
            person_id: Some(row.get(0)?),
            person_email: row.get(1)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![Value::from(self.person_email.clone())]
    }
}

impl TableRow for Permission {
    const TABLE: &'static str = "permission";
    const SELECT: &'static str =
        "rowid, person, permission_name, permission_item, permission_entity";
    const WRITTEN: &'static [&'static str] = &[];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(Permission {
            person: Person {
                person_id: Some(row.get(1)?),
                ..Default::default()
            },
            permission_name: parsed(row, 2)?,
            permission_item: parsed(row, 3)?,
            permission_entity: row.get(4)?,
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![]
    }
}

impl TableRow for StoreLocation {
    const TABLE: &'static str = "store_location";
    const SELECT: &'static str =
        "store_location_id, store_location_name, store_location_color, store_location";
    const WRITTEN: &'static [&'static str] = &["store_location_name", "store_location_color"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(StoreLocation {
            store_location_id: Some(row.get(0)?),
            store_location_name: row.get(1)?,
            store_location_color: row.get(2)?,
            store_location: with_id(row.get(3)?, |parent: &mut StoreLocation, id| {
                parent.store_location_id = Some(id);
            })
            .map(Box::new),
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![
            Value::from(self.store_location_name.clone()),
            Value::from(self.store_location_color.clone()),
        ]
    }
}

impl TableRow for Product {
    const TABLE: &'static str = "product";
    const SELECT: &'static str = "product_id, product_type, product_inchi, product_inchikey, \
                                  product_canonical_smiles, product_specificity, product_msds, \
                                  product_twod_formula, product_threed_formula, \
                                  product_disposal_comment, product_remark, product_sheet, \
                                  product_molecular_weight, product_temperature, \
                                  product_concentration, product_number_per_carton, \
                                  product_number_per_bag, unit_molecular_weight, \
                                  unit_temperature, unit_concentration, producer_ref, name";
    const WRITTEN: &'static [&'static str] = &[
        "product_inchi",
        "product_inchikey",
        "product_canonical_smiles",
        "product_specificity",
        "product_msds",
        "product_twod_formula",
        "product_threed_formula",
        "product_disposal_comment",
        "product_remark",
        "product_sheet",
    ];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(Product {
            product_id: Some(row.get(0)?),
            product_type: parsed(row, 1)?,
            product_inchi: row.get(2)?,
            product_inchikey: row.get(3)?,
            product_canonical_smiles: row.get(4)?,
            product_specificity: row.get(5)?,
            product_msds: row.get(6)?,
            product_twod_formula: row.get(7)?,
            product_threed_formula: row.get(8)?,
            product_disposal_comment: row.get(9)?,
            product_remark: row.get(10)?,
            product_sheet: row.get(11)?,
            product_molecular_weight: row.get(12)?,
            product_temperature: row.get(13)?,
            product_concentration: row.get(14)?,
            product_number_per_carton: row.get(15)?,
            product_number_per_bag: row.get(16)?,
            unit_molecular_weight: unit(row, 17)?,
            unit_temperature: unit(row, 18)?,
            unit_concentration: unit(row, 19)?,
            producer_ref: with_id(row.get(20)?, |producer_ref: &mut ProducerRef, id| {
                producer_ref.producer_ref_id = Some(id);
            }),
            name: Name {
                name_id: Some(row.get(21)?),
                ..Default::default()
            },
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![
            Value::from(self.product_inchi.clone()),
            Value::from(self.product_inchikey.clone()),
            Value::from(self.product_canonical_smiles.clone()),
            Value::from(self.product_specificity.clone()),
            Value::from(self.product_msds.clone()),
            Value::from(self.product_twod_formula.clone()),
            Value::from(self.product_threed_formula.clone()),
            Value::from(self.product_disposal_comment.clone()),
            Value::from(self.product_remark.clone()),
            Value::from(self.product_sheet.clone()),
        ]
    }
}

impl TableRow for Storage {
    const TABLE: &'static str = "storage";
    const SELECT: &'static str = "storage_id, storage_entry_date, storage_exit_date, \
                                  storage_opening_date, storage_expiration_date, \
                                  storage_comment, storage_reference, storage_batch_number, \
                                  storage_barecode, storage_quantity, storage_concentration, \
                                  storage_number_of_bag, storage_number_of_carton, \
                                  unit_quantity, unit_concentration";
    const WRITTEN: &'static [&'static str] = &[
        "storage_comment",
        "storage_reference",
        "storage_batch_number",
        "storage_barecode",
    ];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(Storage {
            storage_id: Some(row.get(0)?),
            storage_entry_date: date(row, 1)?,
            storage_exit_date: date(row, 2)?,
            storage_opening_date: date(row, 3)?,
            storage_expiration_date: date(row, 4)?,
            storage_comment: row.get(5)?,
            storage_reference: row.get(6)?,
            storage_batch_number: row.get(7)?,
            storage_barecode: row.get(8)?,
            storage_quantity: row.get(9)?,
            storage_concentration: row.get(10)?,
            storage_number_of_bag: row.get(11)?,
            storage_number_of_carton: row.get(12)?,
            unit_quantity: unit(row, 13)?,
            unit_concentration: unit(row, 14)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![
            Value::from(self.storage_comment.clone()),
            Value::from(self.storage_reference.clone()),
            Value::from(self.storage_batch_number.clone()),
            Value::from(self.storage_barecode.clone()),
        ]
    }
}

impl TableRow for Borrowing {
    const TABLE: &'static str = "borrowing";
    const SELECT: &'static str = "borrowing_id, borrowing_comment, person, storage";
    const WRITTEN: &'static [&'static str] = &["borrowing_comment"];

    fn from_row(row: &Row) -> rusqlite::Result<Self> {
        Ok(Borrowing {
            borrowing_id: Some(row.get(0)?),
            borrowing_comment: row.get(1)?,
            person: row.get(2)?,
            storage: row.get(3)?,
            ..Default::default()
        })
    }

    fn written_values(&self) -> Vec<Value> {
        vec![Value::from(self.borrowing_comment.clone())]
    }
}

/// Checks the rows of the table of `T` with `check`, the
/// `sanitize_and_validate` of `T`: a row is a problem if it is invalid, or if
/// `check` changes it.
fn check_table<T: TableRow>(
    db: &Connection,
    problems: &mut Vec<String>,
    check: impl Fn(&mut T) -> Result<(), ValidationError>,
) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    let table = T::TABLE;

    debug!("- checking {table}");

    let rows: Vec<(u64, T)> = db
        .prepare(&format!("SELECT {} FROM {table}", T::SELECT))?
        .query_map([], |row| Ok((row.get(0)?, T::from_row(row)?)))?
        .collect::<Result<_, _>>()?;

    for (row_id, row) in rows {
        let mut checked_row = row.clone();

        if let Err(err) = check(&mut checked_row) {
            problems.push(format!("{table} {row_id}: {err}"));
            continue;
        }

        let values = row.written_values();
        debug_assert_eq!(values.len(), T::WRITTEN.len(), "{table}: WRITTEN");
        let changed: Vec<(&str, Value)> = T::WRITTEN
            .iter()
            .zip(values.into_iter().zip(checked_row.written_values()))
            .filter(|(_, (value, checked_value))| value != checked_value)
            .map(|(column, (_, checked_value))| (*column, checked_value))
            .collect();
        if !changed.is_empty() {
            problems.push(format!("{table} {row_id}: not clean, expected {changed:?}"));
        }
    }

    Ok(())
}

/// A unit column: the unit with only its id.
fn unit(row: &Row, index: usize) -> rusqlite::Result<Option<Unit>> {
    Ok(with_id(row.get(index)?, |unit: &mut Unit, id| {
        unit.unit_id = Some(id);
    }))
}

/// A `chimitheque_types` value with only its id, for the references of a row.
fn with_id<T: Default>(id: Option<u64>, set_id: fn(&mut T, u64)) -> Option<T> {
    id.map(|id| {
        let mut item = T::default();
        set_id(&mut item, id);
        item
    })
}

/// A timestamp column as a date.
fn date(row: &Row, index: usize) -> rusqlite::Result<Option<DateTime<Utc>>> {
    Ok(row
        .get::<_, Option<i64>>(index)?
        .and_then(|timestamp| DateTime::from_timestamp(timestamp, 0)))
}

/// A text column parsed into a `chimitheque_types` enum.
fn parsed<T: FromStr<Err = ParseError>>(row: &Row, index: usize) -> rusqlite::Result<T> {
    T::from_str(&row.get::<_, String>(index)?)
        .map_err(|err| rusqlite::Error::FromSqlConversionFailure(index, Type::Text, Box::new(err)))
}

#[cfg(test)]
#[path = "check_tests.rs"]
mod check_tests;
