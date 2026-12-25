-- Converts the database of the previous version, attached as Y, into the new
-- database, its tables created and empty. Run by `migrate` (src/lib.rs), in a
-- transaction, the foreign keys off: the rows are copied with their ids, in
-- any order.
--
-- The values are cleaned by the SQL functions of src/clean.rs, with the rules
-- of chimitheque_types, as the backend would save them: each logs what happens
-- to an invalid value. They are called once per row: in the INSERT of the row,
-- or in a MATERIALIZED common table expression when the cleaned value is used
-- several times.
--
-- Labels: the rows of the same cleaned label are merged into the one with the
-- lowest id (`merged`, an info log), and their references follow it: the maps
-- below give the id of the merged row of each row of the previous version,
-- NULL for an invalid label (`clean_label`, not copied: the rows referring to
-- it lose it). A CAS number or a hazard statement merged gets the CMR codes of
-- all its rows, a statement the label of its first row. The people and the
-- entities are never merged: they get their id as suffix, an email as plus
-- address (`suffixed`, an error log).

CREATE TEMP TABLE category_map AS
WITH cleaned AS MATERIALIZED (
	SELECT category_id AS id, clean_label('category', category_id, category_label) AS label
	FROM Y.category
)
SELECT id AS old_id, label,
	merged('category', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE class_of_compound_map AS
WITH cleaned AS MATERIALIZED (
	SELECT classofcompound_id AS id, clean_label('class_of_compound', classofcompound_id, classofcompound_label) AS label
	FROM Y.classofcompound
)
SELECT id AS old_id, label,
	merged('class_of_compound', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE ce_number_map AS
WITH cleaned AS MATERIALIZED (
	SELECT cenumber_id AS id, clean_label('ce_number', cenumber_id, cenumber_label) AS label
	FROM Y.cenumber
)
SELECT id AS old_id, label,
	merged('ce_number', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

-- An empirical formula is stored sorted: "OC3H6" and "C3H6O" are merged.
CREATE TEMP TABLE empirical_formula_map AS
WITH cleaned AS MATERIALIZED (
	SELECT empiricalformula_id AS id, clean_label('empirical_formula', empiricalformula_id, empiricalformula_label) AS label
	FROM Y.empiricalformula
)
SELECT id AS old_id, label,
	merged('empirical_formula', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE linear_formula_map AS
WITH cleaned AS MATERIALIZED (
	SELECT linearformula_id AS id, clean_label('linear_formula', linearformula_id, linearformula_label) AS label
	FROM Y.linearformula
)
SELECT id AS old_id, label,
	merged('linear_formula', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

-- A name is uppercased.
CREATE TEMP TABLE name_map AS
WITH cleaned AS MATERIALIZED (
	SELECT name_id AS id, clean_label('name', name_id, name_label) AS label
	FROM Y.name
)
SELECT id AS old_id, label,
	merged('name', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE physical_state_map AS
WITH cleaned AS MATERIALIZED (
	SELECT physicalstate_id AS id, clean_label('physical_state', physicalstate_id, physicalstate_label) AS label
	FROM Y.physicalstate
)
SELECT id AS old_id, label,
	merged('physical_state', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE producer_map AS
WITH cleaned AS MATERIALIZED (
	SELECT producer_id AS id, clean_label('producer', producer_id, producer_label) AS label
	FROM Y.producer
)
SELECT id AS old_id, label,
	merged('producer', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE signal_word_map AS
WITH cleaned AS MATERIALIZED (
	SELECT signalword_id AS id, clean_label('signal_word', signalword_id, signalword_label) AS label
	FROM Y.signalword
)
SELECT id AS old_id, label,
	merged('signal_word', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE supplier_map AS
WITH cleaned AS MATERIALIZED (
	SELECT supplier_id AS id, clean_label('supplier', supplier_id, supplier_label) AS label
	FROM Y.supplier
)
SELECT id AS old_id, label,
	merged('supplier', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE tag_map AS
WITH cleaned AS MATERIALIZED (
	SELECT tag_id AS id, clean_label('tag', tag_id, tag_label) AS label
	FROM Y.tag
)
SELECT id AS old_id, label,
	merged('tag', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

-- A producer or supplier reference is merged with the references of the same
-- label of its merged producer or supplier. The references of a producer or a
-- supplier not copied are not either.
CREATE TEMP TABLE producer_ref_map AS
WITH cleaned AS MATERIALIZED (
	SELECT producerref_id AS id,
		clean_label('producer_ref', producerref_id, producerref_label) AS label,
		(SELECT new_id FROM producer_map WHERE old_id = producerref.producer) AS producer
	FROM Y.producerref
)
SELECT id AS old_id, label, producer,
	merged('producer_ref', id, CASE WHEN producer IS NOT NULL THEN label END,
		MIN(id) OVER (PARTITION BY producer, label)) AS new_id
FROM cleaned;

CREATE TEMP TABLE supplier_ref_map AS
WITH cleaned AS MATERIALIZED (
	SELECT supplierref_id AS id,
		clean_label('supplier_ref', supplierref_id, supplierref_label) AS label,
		(SELECT new_id FROM supplier_map WHERE old_id = supplierref.supplier) AS supplier
	FROM Y.supplierref
)
SELECT id AS old_id, label, supplier,
	merged('supplier_ref', id, CASE WHEN supplier IS NOT NULL THEN label END,
		MIN(id) OVER (PARTITION BY supplier, label)) AS new_id
FROM cleaned;

-- A CAS number is merged with the ones of the same label, its invalid CMR
-- codes dropped.
CREATE TEMP TABLE cas_number_map AS
WITH cleaned AS MATERIALIZED (
	SELECT casnumber_id AS id,
		clean_label('cas_number', casnumber_id, casnumber_label) AS label,
		clean_cmr('cas_number', casnumber_id, casnumber_cmr) AS cmr
	FROM Y.casnumber
)
SELECT id AS old_id, label, cmr,
	merged('cas_number', id, label, MIN(id) OVER (PARTITION BY label)) AS new_id
FROM cleaned;

-- A hazard or precautionary statement is merged with the ones of the same
-- reference; one of an invalid reference or label is not copied.
CREATE TEMP TABLE hazard_statement_map AS
WITH cleaned AS MATERIALIZED (
	SELECT hazardstatement_id AS id,
		clean_label('hazard_statement_reference', hazardstatement_id, hazardstatement_reference) AS reference,
		clean_label('hazard_statement_label', hazardstatement_id, hazardstatement_label) AS label,
		clean_cmr('hazard_statement', hazardstatement_id, hazardstatement_cmr) AS cmr
	FROM Y.hazardstatement
),
valid AS (
	SELECT id, CASE WHEN label IS NOT NULL THEN reference END AS reference, label, cmr
	FROM cleaned
)
SELECT id AS old_id, reference, label, cmr,
	merged('hazard_statement', id, reference, MIN(id) OVER (PARTITION BY reference)) AS new_id
FROM valid;

CREATE TEMP TABLE precautionary_statement_map AS
WITH cleaned AS MATERIALIZED (
	SELECT precautionarystatement_id AS id,
		clean_label('precautionary_statement_reference', precautionarystatement_id, precautionarystatement_reference) AS reference,
		clean_label('precautionary_statement_label', precautionarystatement_id, precautionarystatement_label) AS label
	FROM Y.precautionarystatement
),
valid AS (
	SELECT id, CASE WHEN label IS NOT NULL THEN reference END AS reference, label
	FROM cleaned
)
SELECT id AS old_id, reference, label,
	merged('precautionary_statement', id, reference, MIN(id) OVER (PARTITION BY reference)) AS new_id
FROM valid;

INSERT INTO category (category_id, category_label)
SELECT new_id, label FROM category_map WHERE old_id = new_id;

INSERT INTO class_of_compound (class_of_compound_id, class_of_compound_label)
SELECT new_id, label FROM class_of_compound_map WHERE old_id = new_id;

INSERT INTO ce_number (ce_number_id, ce_number_label)
SELECT new_id, label FROM ce_number_map WHERE old_id = new_id;

INSERT INTO empirical_formula (empirical_formula_id, empirical_formula_label)
SELECT new_id, label FROM empirical_formula_map WHERE old_id = new_id;

INSERT INTO linear_formula (linear_formula_id, linear_formula_label)
SELECT new_id, label FROM linear_formula_map WHERE old_id = new_id;

INSERT INTO name (name_id, name_label)
SELECT new_id, label FROM name_map WHERE old_id = new_id;

INSERT INTO physical_state (physical_state_id, physical_state_label)
SELECT new_id, label FROM physical_state_map WHERE old_id = new_id;

INSERT INTO producer (producer_id, producer_label)
SELECT new_id, label FROM producer_map WHERE old_id = new_id;

INSERT INTO signal_word (signal_word_id, signal_word_label)
SELECT new_id, label FROM signal_word_map WHERE old_id = new_id;

INSERT INTO supplier (supplier_id, supplier_label)
SELECT new_id, label FROM supplier_map WHERE old_id = new_id;

INSERT INTO tag (tag_id, tag_label)
SELECT new_id, label FROM tag_map WHERE old_id = new_id;

INSERT INTO producer_ref (producer_ref_id, producer_ref_label, producer)
SELECT new_id, label, producer FROM producer_ref_map WHERE old_id = new_id;

INSERT INTO supplier_ref (supplier_ref_id, supplier_ref_label, supplier)
SELECT new_id, label, supplier FROM supplier_ref_map WHERE old_id = new_id;

INSERT INTO cas_number (cas_number_id, cas_number_label, cas_number_cmr)
SELECT new_id, label,
	REPLACE(GROUP_CONCAT(DISTINCT cmr ORDER BY cmr), ',', ' ')
FROM cas_number_map
WHERE new_id IS NOT NULL
GROUP BY new_id;

INSERT INTO hazard_statement (
	hazard_statement_id,
	hazard_statement_label,
	hazard_statement_reference,
	hazard_statement_cmr
)
SELECT new_id,
	(SELECT first.label FROM hazard_statement_map first WHERE first.old_id = merged.new_id),
	reference,
	REPLACE(GROUP_CONCAT(DISTINCT cmr ORDER BY cmr), ',', ' ')
FROM hazard_statement_map merged
WHERE new_id IS NOT NULL
GROUP BY new_id;

INSERT INTO precautionary_statement (
	precautionary_statement_id,
	precautionary_statement_label,
	precautionary_statement_reference
)
SELECT new_id, label, reference
FROM precautionary_statement_map
WHERE old_id = new_id;

INSERT INTO symbol (symbol_label) VALUES ('GHS01'), ('GHS02'), ('GHS03'), ('GHS04'), ('GHS05'), ('GHS06'), ('GHS07'), ('GHS08'), ('GHS09');

-- Entities: an empty name gets the id of the entity as placeholder
-- (`clean_entity_name`, an error log).
INSERT INTO entity (entity_id, entity_name, entity_description)
WITH cleaned AS MATERIALIZED (
	SELECT entity_id AS id,
		clean_entity_name(entity_id, entity_name) AS name,
		entity_description
	FROM Y.entity
)
SELECT id,
	suffixed('entity', id, name, MIN(id) OVER (PARTITION BY name)),
	clean_text(entity_description)
FROM cleaned;

-- The permissions of the previous version, converted at the end of this file,
-- once the people, their entities and the managers are copied. An entity of -1
-- means all the entities.
CREATE TEMP TABLE old_permission AS
SELECT person,
	permission_perm_name AS name,
	permission_item_name AS item,
	NULLIF(permission_entity_id, -1) AS entity
FROM Y.permission;

-- The admins of the previous version: all on all the items of all the
-- entities. An admin has no entity, manages no entity and has no permission:
-- their memberships and managed entities are dropped.
CREATE TEMP TABLE old_admin AS
SELECT DISTINCT person FROM old_permission
WHERE name = 'all' AND item = 'all' AND entity IS NULL;

-- The emails are trimmed and lowercased, all valid (checked by `migrate`
-- first); the people of the same email get their id as plus address
-- (user+8@x), but the one with the lowest id.
INSERT INTO person (person_id, person_email)
WITH cleaned AS MATERIALIZED (
	SELECT person_id AS id, clean_email(person_id, person_email) AS email
	FROM Y.person
)
SELECT id, suffixed('person', id, email, MIN(id) OVER (PARTITION BY email))
FROM cleaned;

INSERT INTO personentities (
	personentities_person_id,
	personentities_entity_id
)
SELECT personentities_person_id, personentities_entity_id
FROM Y.personentities
WHERE personentities_person_id NOT IN (SELECT person FROM old_admin);

-- A manager is a member of the entities they manage.
INSERT INTO personentities (
	personentities_person_id,
	personentities_entity_id
)
SELECT DISTINCT entitypeople_person_id, entitypeople_entity_id
FROM Y.entitypeople
WHERE entitypeople_person_id NOT IN (SELECT person FROM old_admin)
	AND NOT EXISTS (SELECT 1 FROM personentities
		WHERE personentities_person_id = entitypeople_person_id
			AND personentities_entity_id = entitypeople_entity_id);

INSERT into entitypeople (
	entitypeople_entity_id,
	entitypeople_person_id
)
SELECT entitypeople_entity_id, entitypeople_person_id
FROM Y.entitypeople
WHERE entitypeople_person_id NOT IN (SELECT person FROM old_admin);

-- Units: the units of a new database, with their ids (UNITS in
-- chimitheque_defines: keep both lists the same). The units of the previous
-- version had other ids, and wrong multipliers and parents: they are matched
-- by label, and the copied products and storages are given the new ids.
INSERT INTO unit (unit_id, unit_label, unit_multiplier, unit_type, unit) VALUES
	(1, 'L', 1.0, 'quantity', NULL),
	(2, 'mL', 0.001, 'quantity', 1),
	(3, 'µL', 1.0e-06, 'quantity', 1),
	(4, 'g', 1.0, 'quantity', NULL),
	(5, 'kg', 1000.0, 'quantity', 4),
	(7, 'mg', 0.001, 'quantity', 4),
	(8, 'µg', 1.0e-06, 'quantity', 4),
	(9, 'm', 1.0, 'quantity', NULL),
	(10, 'dm', 0.1, 'quantity', 9),
	(11, 'cm', 0.01, 'quantity', 9),
	(12, 'K', 1.0, 'temperature', NULL),
	(13, '°F', 255.928, 'temperature', 12),
	(14, '°C', 274.15, 'temperature', 12),
	(15, 'mM', 1.0, 'concentration', NULL),
	(16, 'nM', 1.0e-06, 'concentration', 15),
	(17, 'µM', 1.0e-03, 'concentration', 15),
	(18, 'g/L', 1.0, 'concentration', NULL),
	(19, 'ng/L', 1.0e-09, 'concentration', 18),
	(20, 'µg/L', 1.0e-06, 'concentration', 18),
	(21, 'mg/L', 1.0e-03, 'concentration', 18),
	(22, '%', 1.0, 'concentration', NULL),
	(23, 'X', 1.0, 'concentration', NULL),
	(24, 'g/mol', 1.0, 'molecular_weight', NULL),
	(25, 'item', 1.0, 'quantity', NULL);

CREATE TEMP TABLE old_unit AS
SELECT unit_id, clean_label('unit', unit_id, REPLACE(unit_label, '°K', 'K')) AS label,
	unit_multiplier, unit_type
FROM Y.unit;

-- The units of the previous version unknown here, e.g. added by hand, are
-- copied with a new id and no parent. A unit with an unknown type, or a
-- multiplier not greater than 0, can not be: the products and storages using
-- it lose their unit, and get the default one below.
INSERT INTO unit (unit_label, unit_multiplier, unit_type)
SELECT label, unit_multiplier, unit_type
FROM (
	SELECT label, unit_id, unit_multiplier, unit_type,
		MIN(unit_id) OVER (PARTITION BY label) AS first_id
	FROM old_unit
	WHERE label IS NOT NULL
		AND unit_type IN ('quantity', 'concentration', 'temperature', 'molecular_weight')
		AND unit_multiplier > 0
)
-- Merged by label: the first one is kept.
WHERE unit_id = first_id
	AND label NOT IN (SELECT unit_label FROM unit);

-- The new id and type of each unit of the previous version.
CREATE TEMP TABLE unit_map AS
SELECT old_unit.unit_id AS old_id, new_unit.unit_id AS new_id, new_unit.unit_type AS unit_type
FROM old_unit
JOIN unit new_unit ON new_unit.unit_label = old_unit.label;

DROP TABLE old_unit;

-- A value needs its unit, of its type. The products and storages are copied
-- with the new ids of their units, if they have the type of their value; a
-- value without unit, in the previous version or after the mapping, gets a
-- default one: a quantity is a number of items (25), a
-- temperature in °C (14) and a concentration in % (22). The products of the
-- previous version have no concentration unit: all their concentrations get %.
-- A unit without value is dropped: a number out of range is dropped
-- (`clean_number`, an error log), with its unit.

-- The products, their numbers cleaned. A consumable has a number per carton,
-- a biological reagent a producer reference in the previous version; the
-- other products are chemicals.
CREATE TEMP TABLE product_clean AS
WITH cleaned AS MATERIALIZED (
	SELECT product_id,
		clean_number('product_concentration', product_id, product_concentration) AS concentration,
		clean_number('product_temperature', product_id, product_temperature) AS temperature,
		clean_number('product_number_per_carton', product_id, product_number_per_carton) AS number_per_carton,
		clean_number('product_number_per_bag', product_id, product_number_per_bag) AS number_per_bag,
		(SELECT new_id FROM producer_ref_map WHERE old_id = producerref) AS producer_ref,
		producerref AS old_producer_ref,
		(SELECT new_id FROM name_map WHERE old_id = name) AS name,
		name AS old_name
	FROM Y.product
)
SELECT *,
	CASE
		WHEN number_per_carton IS NOT NULL THEN 'cons'
		WHEN old_producer_ref IS NOT NULL THEN 'bio'
		ELSE 'chem'
	END AS type
FROM cleaned;

-- Biological products and consumables need a producer reference: those
-- without one, or whose reference is not copied, are given an "unknown" one,
-- of an "unknown" producer, created only when needed (`unknown_producer_ref`,
-- an error log).
INSERT INTO producer (producer_label)
SELECT 'unknown'
WHERE EXISTS (SELECT 1 FROM product_clean WHERE type IN ('bio', 'cons') AND producer_ref IS NULL)
	AND NOT EXISTS (SELECT 1 FROM producer WHERE producer_label = 'unknown');

INSERT OR IGNORE INTO producer_ref (producer_ref_label, producer)
SELECT 'unknown', producer_id
FROM producer
WHERE producer_label = 'unknown'
	AND EXISTS (SELECT 1 FROM product_clean WHERE type IN ('bio', 'cons') AND producer_ref IS NULL);

-- A product whose name is not copied gets the name "UNNAMED <id>"
-- (`unnamed_product`, an error log).
INSERT OR IGNORE INTO name (name_label)
SELECT unnamed_product(product_id, old_name)
FROM product_clean
WHERE name IS NULL;

INSERT into product (
	product_id,
	product_type,
	product_specificity,
	product_msds,
	product_restricted,
	product_radioactive,
	product_threed_formula,
	product_twod_formula,
	product_disposal_comment,
	product_remark,
	product_sheet,
	product_concentration,
	product_temperature,
	cas_number,
	ce_number,
	person,
	empirical_formula,
	linear_formula,
	physical_state,
	signal_word,
	name,
	producer_ref,
	unit_temperature,
	unit_concentration,
	category,
	product_number_per_carton,
	product_number_per_bag
)
SELECT product.product_id,
	type,
	clean_text(product_specificity),
	clean_text(product_msds),
	product_restricted,
	product_radioactive,
	clean_text(product_threedformula),
	clean_text(product_twodformula),
	clean_text(product_disposalcomment),
	clean_text(product_remark),
	clean_text(product_sheet),
	clean.concentration,
	clean.temperature,
	(SELECT new_id FROM cas_number_map WHERE old_id = casnumber),
	(SELECT new_id FROM ce_number_map WHERE old_id = cenumber),
	person,
	(SELECT new_id FROM empirical_formula_map WHERE old_id = empiricalformula),
	(SELECT new_id FROM linear_formula_map WHERE old_id = linearformula),
	(SELECT new_id FROM physical_state_map WHERE old_id = physicalstate),
	(SELECT new_id FROM signal_word_map WHERE old_id = signalword),
	COALESCE(clean.name, (SELECT name_id FROM name WHERE name_label = 'UNNAMED ' || product.product_id)),
	CASE
		WHEN clean.producer_ref IS NOT NULL OR type = 'chem' THEN clean.producer_ref
		ELSE unknown_producer_ref(product.product_id, type, old_producer_ref, (
			SELECT producer_ref_id
			FROM producer_ref
			JOIN producer ON producer.producer_id = producer_ref.producer
			WHERE producer_label = 'unknown' AND producer_ref_label = 'unknown'
		))
	END,
	CASE WHEN clean.temperature IS NOT NULL THEN COALESCE(
		(SELECT new_id FROM unit_map WHERE old_id = unit_temperature AND unit_type = 'temperature'),
		14
	) END,
	CASE WHEN clean.concentration IS NOT NULL THEN 22 END,
	(SELECT new_id FROM category_map WHERE old_id = category),
	clean.number_per_carton,
	clean.number_per_bag
FROM Y.product
JOIN product_clean clean ON clean.product_id = product.product_id;

DROP TABLE product_clean;

INSERT INTO productclassesofcompounds (
	productclassesofcompounds_product_id,
	productclassesofcompounds_class_of_compound_id
)
SELECT DISTINCT productclassofcompound_product_id, new_id
FROM Y.productclassofcompound
JOIN class_of_compound_map ON old_id = productclassofcompound_classofcompound_id
WHERE new_id IS NOT NULL;

INSERT INTO producthazardstatements (
	producthazardstatements_product_id,
	producthazardstatements_hazard_statement_id
)
SELECT DISTINCT producthazardstatements_product_id, new_id
FROM Y.producthazardstatements
JOIN hazard_statement_map ON old_id = producthazardstatements_hazardstatement_id
WHERE new_id IS NOT NULL;

INSERT INTO productprecautionarystatements (
	productprecautionarystatements_product_id,
	productprecautionarystatements_precautionary_statement_id
)
SELECT DISTINCT productprecautionarystatements_product_id, new_id
FROM Y.productprecautionarystatements
JOIN precautionary_statement_map ON old_id = productprecautionarystatements_precautionarystatement_id
WHERE new_id IS NOT NULL;

INSERT INTO productsupplierrefs (
	productsupplierrefs_product_id,
	productsupplierrefs_supplier_ref_id
)
SELECT DISTINCT productsupplierrefs_product_id, new_id
FROM Y.productsupplierrefs
JOIN supplier_ref_map ON old_id = productsupplierrefs_supplierref_id
WHERE new_id IS NOT NULL;

INSERT INTO productsymbols (
	productsymbols_product_id,
	productsymbols_symbol_id
)
SELECT productsymbols_product_id,
	productsymbols_symbol_id
FROM Y.productsymbols;

INSERT INTO productsynonyms (
	productsynonyms_product_id,
	productsynonyms_name_id
)
SELECT DISTINCT productsynonyms_product_id, new_id
FROM Y.productsynonyms
JOIN name_map ON old_id = productsynonyms_name_id
WHERE new_id IS NOT NULL;

INSERT INTO producttags (
	producttags_product_id,
	producttags_tag_id
)
SELECT DISTINCT producttags_product_id, new_id
FROM Y.producttags
JOIN tag_map ON old_id = producttags_tag_id
WHERE new_id IS NOT NULL;

INSERT INTO bookmark (
	bookmark_id,
	person,
	product
)
SELECT bookmark_id,
	person,
	product
FROM Y.bookmark;

-- The storages of the previous version are kept wherever they are, in a store
-- location that can store or not. A date before the entry date is dropped
-- (`clean_date`, an error log).
INSERT INTO storage (
	storage_id,
	storage_creation_date,
	storage_modification_date,
	storage_entry_date,
	storage_exit_date,
	storage_opening_date,
	storage_expiration_date,
	storage_quantity,
	storage_barecode,
	storage_comment,
	storage_reference,
	storage_batch_number,
	storage_to_destroy,
	storage_archive,
	storage_qrcode,
	storage_concentration,
	storage_number_of_bag,
	storage_number_of_carton,
	person,
	product,
	store_location,
	unit_concentration,
	unit_quantity,
	supplier,
	storage
)
-- A history row belongs to a current storage: one of another history row goes
-- to the current storage of the latter.
WITH RECURSIVE history_parent (id, parent_id) AS (
	SELECT storage_id, storage FROM Y.storage
	WHERE storage IS NOT NULL
	UNION
	SELECT history_parent.id, parent.storage FROM history_parent
	JOIN Y.storage parent ON parent.storage_id = history_parent.parent_id
	WHERE parent.storage IS NOT NULL
),
cleaned AS MATERIALIZED (
	SELECT storage_id AS id,
		CAST(unixepoch(storage_entrydate) AS INTEGER) AS entry_date,
		clean_number('storage_quantity', storage_id, storage_quantity) AS quantity,
		clean_number('storage_concentration', storage_id, storage_concentration) AS concentration
	FROM Y.storage
)
SELECT storage_id,
	CAST(unixepoch(storage_creationdate) AS INTEGER),
	CAST(unixepoch(storage_modificationdate) AS INTEGER),
	entry_date,
	clean_date('storage_exit_date', storage_id, CAST(unixepoch(storage_exitdate) AS INTEGER), entry_date),
	clean_date('storage_opening_date', storage_id, CAST(unixepoch(storage_openingdate) AS INTEGER), entry_date),
	clean_date('storage_expiration_date', storage_id, CAST(unixepoch(storage_expirationdate) AS INTEGER), entry_date),
	quantity,
	clean_text(storage_barecode),
	clean_text(storage_comment),
	clean_text(storage_reference),
	clean_text(storage_batchnumber),
	COALESCE(storage_todestroy, 0),
	storage_archive,
	storage_qrcode,
	concentration,
	clean_number('storage_number_of_bag', storage_id, storage_number_of_bag),
	clean_number('storage_number_of_carton', storage_id, storage_number_of_carton),
	person,
	product,
	storelocation,
	CASE WHEN concentration IS NOT NULL THEN COALESCE(
		(SELECT new_id FROM unit_map WHERE old_id = unit_concentration AND unit_type = 'concentration'),
		22
	) END,
	CASE WHEN quantity IS NOT NULL THEN COALESCE(
		(SELECT new_id FROM unit_map WHERE old_id = unit_quantity AND unit_type = 'quantity'),
		25
	) END,
	(SELECT new_id FROM supplier_map WHERE old_id = supplier),
	COALESCE(
		(SELECT history_parent.parent_id FROM history_parent
			JOIN Y.storage current_storage ON current_storage.storage_id = history_parent.parent_id
			WHERE history_parent.id = old_storage.storage_id AND current_storage.storage IS NULL),
		storage
	)
FROM Y.storage old_storage
JOIN cleaned ON cleaned.id = old_storage.storage_id;

DROP TABLE unit_map;

INSERT INTO borrowing (
	borrowing_id,
	borrowing_comment,
	person,
	borrower,
	storage
)
SELECT borrowing_id,
	clean_text(borrowing_comment),
	person,
	borrower,
	storage
FROM Y.borrowing
-- The rules of the lending (a storage not archived, lent to a person of its
-- entity) do not apply to the borrowings of the previous version. A storage
-- history row can not be borrowed: its borrowing is dropped.
WHERE storage NOT IN (SELECT storage_id FROM Y.storage WHERE storage IS NOT NULL);

-- A store location is in the entity of its parent, and not inside itself:
-- one in another entity than its parent, or inside itself, loses its parent.
-- An empty name gets the id of the store location as placeholder
-- (`clean_store_location_name`, an error log), an invalid color is dropped
-- (`clean_color`, an error log).
INSERT INTO store_location (
	store_location_id,
	store_location_name,
	store_location_color,
	store_location_can_store,
	store_location_full_path,
	entity,
	store_location
)
WITH RECURSIVE ancestor (id, ancestor_id) AS (
	SELECT storelocation_id, storelocation FROM Y.storelocation
	WHERE storelocation IS NOT NULL
	UNION
	SELECT ancestor.id, parent.storelocation FROM ancestor
	JOIN Y.storelocation parent ON parent.storelocation_id = ancestor.ancestor_id
	WHERE parent.storelocation IS NOT NULL
)
SELECT child.storelocation_id,
	clean_store_location_name(child.storelocation_id, child.storelocation_name),
	clean_color(child.storelocation_id, child.storelocation_color),
	child.storelocation_canstore,
	child.storelocation_fullpath,
	child.entity,
	CASE
		WHEN EXISTS (SELECT 1 FROM ancestor
			WHERE id = child.storelocation_id AND ancestor_id = child.storelocation_id) THEN NULL
		WHEN (SELECT entity FROM Y.storelocation parent
			WHERE parent.storelocation_id = child.storelocation) <> child.entity THEN NULL
		ELSE child.storelocation
	END
FROM Y.storelocation child;

-- Permissions: admins have none, their rights come from their role; managers
-- only on the storages of the entities they do not manage; a person with no
-- entity has no right. See PERMISSIONS.md.

-- Admins: all on all the items of all the entities.
INSERT INTO admin (admin_person_id)
SELECT person FROM old_admin;
DROP TABLE old_admin;

-- The regular people: members of an entity, neither admin nor manager.
CREATE TEMP TABLE regular_person AS
SELECT DISTINCT personentities_person_id AS person FROM personentities
WHERE personentities_person_id NOT IN (SELECT admin_person_id FROM admin)
	AND personentities_person_id NOT IN (SELECT entitypeople_person_id FROM entitypeople);

-- The storages permissions of the members (managers included, admins aside),
-- on their entities only, but the ones they manage: a permission on all the
-- entities becomes one on each of their entities. One permission per entity,
-- w first: w includes r.
CREATE TEMP TABLE member_entity AS
SELECT DISTINCT personentities_person_id AS person, personentities_entity_id AS entity
FROM personentities
WHERE personentities_person_id NOT IN (SELECT admin_person_id FROM admin)
	AND NOT EXISTS (SELECT 1 FROM entitypeople
		WHERE entitypeople_person_id = personentities_person_id
			AND entitypeople_entity_id = personentities_entity_id);

INSERT OR IGNORE INTO permission (person, permission_name, permission_item, permission_entity)
SELECT DISTINCT o.person, 'w', 'storages', m.entity
FROM old_permission o
JOIN member_entity m ON m.person = o.person
	AND (o.entity IS NULL OR o.entity = m.entity)
WHERE o.item IN ('storages', 'all') AND o.name IN ('w', 'all');

INSERT OR IGNORE INTO permission (person, permission_name, permission_item, permission_entity)
SELECT DISTINCT o.person, 'r', 'storages', m.entity
FROM old_permission o
JOIN member_entity m ON m.person = o.person
	AND (o.entity IS NULL OR o.entity = m.entity)
WHERE o.item IN ('storages', 'all') AND o.name = 'r';

DROP TABLE member_entity;

-- Writing the products.
INSERT OR IGNORE INTO permission (person, permission_name, permission_item, permission_entity)
SELECT DISTINCT o.person, 'w', 'products', NULL
FROM old_permission o
JOIN regular_person r ON r.person = o.person
WHERE o.item IN ('products', 'all') AND o.name IN ('w', 'all');

-- Reading the restricted products: writing the products read them too in the
-- previous version.
INSERT OR IGNORE INTO permission (person, permission_name, permission_item, permission_entity)
SELECT DISTINCT o.person, 'r', 'rproducts', NULL
FROM old_permission o
JOIN regular_person r ON r.person = o.person
WHERE (o.item = 'rproducts' AND o.name IN ('r', 'w', 'all'))
	OR (o.item IN ('products', 'all') AND o.name IN ('w', 'all'));

-- Reading the products, the entities and the people comes with being a member;
-- the other permissions (n, b, people, entities, store_locations) are dropped.
DROP TABLE regular_person;
DROP TABLE old_permission;

DROP TABLE category_map;
DROP TABLE class_of_compound_map;
DROP TABLE ce_number_map;
DROP TABLE empirical_formula_map;
DROP TABLE linear_formula_map;
DROP TABLE name_map;
DROP TABLE physical_state_map;
DROP TABLE producer_map;
DROP TABLE signal_word_map;
DROP TABLE supplier_map;
DROP TABLE tag_map;
DROP TABLE producer_ref_map;
DROP TABLE supplier_ref_map;
DROP TABLE cas_number_map;
DROP TABLE hazard_statement_map;
DROP TABLE precautionary_statement_map;

PRAGMA user_version=10;
