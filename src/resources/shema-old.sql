BEGIN TRANSACTION;
DROP TABLE IF EXISTS "bookmark";
CREATE TABLE "bookmark" (
	"bookmark_id"	integer,
	"person"	integer NOT NULL,
	"product"	integer NOT NULL,
	PRIMARY KEY("bookmark_id"),
	FOREIGN KEY("person") REFERENCES "person"("person_id"),
	FOREIGN KEY("product") REFERENCES "product"("product_id")
);
DROP TABLE IF EXISTS "borrowing";
CREATE TABLE "borrowing" (
	"borrowing_id"	integer,
	"borrowing_comment"	string,
	"person"	integer NOT NULL,
	"borrower"	integer NOT NULL,
	"storage"	integer NOT NULL UNIQUE,
	PRIMARY KEY("borrowing_id"),
	FOREIGN KEY("borrower") REFERENCES "person"("person_id"),
	FOREIGN KEY("person") REFERENCES "person"("person_id"),
	FOREIGN KEY("storage") REFERENCES "storage"("storage_id")
);
DROP TABLE IF EXISTS "captcha";
CREATE TABLE "captcha" (
	"captcha_id"	integer,
	"captcha_token"	string NOT NULL,
	"captcha_text"	string NOT NULL,
	PRIMARY KEY("captcha_id")
);
DROP TABLE IF EXISTS "casnumber";
CREATE TABLE "casnumber" (
	"casnumber_id"	integer,
	"casnumber_label"	string NOT NULL UNIQUE,
	"casnumber_cmr"	string,
	PRIMARY KEY("casnumber_id")
);
DROP TABLE IF EXISTS "category";
CREATE TABLE "category" (
	"category_id"	integer,
	"category_label"	string NOT NULL,
	PRIMARY KEY("category_id")
);
DROP TABLE IF EXISTS "cenumber";
CREATE TABLE "cenumber" (
	"cenumber_id"	integer,
	"cenumber_label"	string NOT NULL UNIQUE,
	PRIMARY KEY("cenumber_id")
);
DROP TABLE IF EXISTS "classofcompound";
CREATE TABLE "classofcompound" (
	"classofcompound_id"	integer,
	"classofcompound_label"	string NOT NULL UNIQUE,
	PRIMARY KEY("classofcompound_id")
);
DROP TABLE IF EXISTS "empiricalformula";
CREATE TABLE "empiricalformula" (
	"empiricalformula_id"	integer,
	"empiricalformula_label"	string NOT NULL UNIQUE,
	PRIMARY KEY("empiricalformula_id")
);
DROP TABLE IF EXISTS "entity";
CREATE TABLE "entity" (
	"entity_id"	integer,
	"entity_name"	string NOT NULL UNIQUE,
	"entity_description"	string,
	PRIMARY KEY("entity_id")
);
DROP TABLE IF EXISTS "entityldapgroups";
CREATE TABLE "entityldapgroups" (
	"entityldapgroups_entity_id"	integer NOT NULL,
	"entityldapgroups_ldapgroup"	string NOT NULL,
	PRIMARY KEY("entityldapgroups_entity_id","entityldapgroups_ldapgroup"),
	FOREIGN KEY("entityldapgroups_entity_id") REFERENCES "entity"("entity_id")
);
DROP TABLE IF EXISTS "entitypeople";
CREATE TABLE "entitypeople" (
	"entitypeople_entity_id"	integer NOT NULL,
	"entitypeople_person_id"	integer NOT NULL,
	PRIMARY KEY("entitypeople_entity_id","entitypeople_person_id"),
	FOREIGN KEY("entitypeople_entity_id") REFERENCES "entity"("entity_id"),
	FOREIGN KEY("entitypeople_person_id") REFERENCES "person"("person_id")
);
DROP TABLE IF EXISTS "hazardstatement";
CREATE TABLE "hazardstatement" (
	"hazardstatement_id"	integer,
	"hazardstatement_label"	string NOT NULL,
	"hazardstatement_reference"	string NOT NULL,
	"hazardstatement_cmr"	string,
	PRIMARY KEY("hazardstatement_id")
);
DROP TABLE IF EXISTS "linearformula";
CREATE TABLE "linearformula" (
	"linearformula_id"	integer,
	"linearformula_label"	string NOT NULL UNIQUE,
	PRIMARY KEY("linearformula_id")
);
DROP TABLE IF EXISTS "name";
CREATE TABLE "name" (
	"name_id"	integer,
	"name_label"	string NOT NULL UNIQUE,
	PRIMARY KEY("name_id")
);
DROP TABLE IF EXISTS "permission";
CREATE TABLE "permission" (
	"permission_id"	integer,
	"person"	integer NOT NULL,
	"permission_perm_name"	string NOT NULL,
	"permission_item_name"	string NOT NULL,
	"permission_entity_id"	integer,
	PRIMARY KEY("permission_id"),
	FOREIGN KEY("person") REFERENCES "person"("person_id")
);
DROP TABLE IF EXISTS "person";
CREATE TABLE "person" (
	"person_id"	integer,
	"person_email"	string NOT NULL,
	"person_password"	string NOT NULL,
	"person_aeskey"	string NOT NULL,
	PRIMARY KEY("person_id")
);
DROP TABLE IF EXISTS "personentities";
CREATE TABLE "personentities" (
	"personentities_person_id"	integer NOT NULL,
	"personentities_entity_id"	integer NOT NULL,
	PRIMARY KEY("personentities_person_id","personentities_entity_id"),
	FOREIGN KEY("personentities_entity_id") REFERENCES "entity"("entity_id"),
	FOREIGN KEY("personentities_person_id") REFERENCES "person"("person_id")
);
DROP TABLE IF EXISTS "physicalstate";
CREATE TABLE "physicalstate" (
	"physicalstate_id"	integer,
	"physicalstate_label"	string NOT NULL UNIQUE,
	PRIMARY KEY("physicalstate_id")
);
DROP TABLE IF EXISTS "precautionarystatement";
CREATE TABLE "precautionarystatement" (
	"precautionarystatement_id"	integer,
	"precautionarystatement_label"	string NOT NULL,
	"precautionarystatement_reference"	string NOT NULL,
	PRIMARY KEY("precautionarystatement_id")
);
DROP TABLE IF EXISTS "producer";
CREATE TABLE "producer" (
	"producer_id"	integer,
	"producer_label"	string NOT NULL,
	PRIMARY KEY("producer_id")
);
DROP TABLE IF EXISTS "producerref";
CREATE TABLE "producerref" (
	"producerref_id"	integer,
	"producerref_label"	string NOT NULL,
	"producer"	integer,
	PRIMARY KEY("producerref_id"),
	FOREIGN KEY("producer") REFERENCES "producer"("producer_id")
);
DROP TABLE IF EXISTS "product";
CREATE TABLE "product" (
	"product_id"	integer,
	"product_specificity"	string,
	"product_msds"	string,
	"product_restricted"	boolean DEFAULT 0,
	"product_radioactive"	boolean DEFAULT 0,
	"product_threedformula"	string,
	"product_twodformula"	string,
	"product_molformula"	blob,
	"product_disposalcomment"	string,
	"product_remark"	string,
	"product_qrcode"	string,
	"product_sheet"	string,
	"product_concentration"	integer,
	"product_temperature"	integer,
	"product_number_per_carton"	integer,
	"product_number_per_bag"	integer,
	"casnumber"	integer,
	"cenumber"	integer,
	"person"	integer NOT NULL,
	"empiricalformula"	integer,
	"linearformula"	integer,
	"physicalstate"	integer,
	"signalword"	integer,
	"name"	integer NOT NULL,
	"producerref"	integer,
	"unit_temperature"	integer,
	"category"	integer,
	PRIMARY KEY("product_id"),
	FOREIGN KEY("casnumber") REFERENCES "casnumber"("casnumber_id"),
	FOREIGN KEY("category") REFERENCES "category"("category_id"),
	FOREIGN KEY("cenumber") REFERENCES "cenumber"("cenumber_id"),
	FOREIGN KEY("empiricalformula") REFERENCES "empiricalformula"("empiricalformula_id"),
	FOREIGN KEY("linearformula") REFERENCES "linearformula"("linearformula_id"),
	FOREIGN KEY("name") REFERENCES "name"("name_id"),
	FOREIGN KEY("person") REFERENCES "person"("person_id"),
	FOREIGN KEY("physicalstate") REFERENCES "physicalstate"("physicalstate_id"),
	FOREIGN KEY("producerref") REFERENCES "producerref"("producerref_id"),
	FOREIGN KEY("signalword") REFERENCES "signalword"("signalword_id"),
	FOREIGN KEY("unit_temperature") REFERENCES "unit"("unit_id")
);
DROP TABLE IF EXISTS "productclassofcompound";
CREATE TABLE "productclassofcompound" (
	"productclassofcompound_product_id"	integer NOT NULL,
	"productclassofcompound_classofcompound_id"	integer NOT NULL,
	PRIMARY KEY("productclassofcompound_product_id","productclassofcompound_classofcompound_id"),
	FOREIGN KEY("productclassofcompound_classofcompound_id") REFERENCES "classofcompound"("classofcompound_id"),
	FOREIGN KEY("productclassofcompound_product_id") REFERENCES "product"("product_id")
);
DROP TABLE IF EXISTS "producthazardstatements";
CREATE TABLE "producthazardstatements" (
	"producthazardstatements_product_id"	integer NOT NULL,
	"producthazardstatements_hazardstatement_id"	integer NOT NULL,
	PRIMARY KEY("producthazardstatements_product_id","producthazardstatements_hazardstatement_id"),
	FOREIGN KEY("producthazardstatements_hazardstatement_id") REFERENCES "hazardstatement"("hazardstatement_id"),
	FOREIGN KEY("producthazardstatements_product_id") REFERENCES "product"("product_id")
);
DROP TABLE IF EXISTS "productprecautionarystatements";
CREATE TABLE "productprecautionarystatements" (
	"productprecautionarystatements_product_id"	integer NOT NULL,
	"productprecautionarystatements_precautionarystatement_id"	integer NOT NULL,
	PRIMARY KEY("productprecautionarystatements_product_id","productprecautionarystatements_precautionarystatement_id"),
	FOREIGN KEY("productprecautionarystatements_precautionarystatement_id") REFERENCES "precautionarystatement"("precautionarystatement_id"),
	FOREIGN KEY("productprecautionarystatements_product_id") REFERENCES "product"("product_id")
);
DROP TABLE IF EXISTS "productsupplierrefs";
CREATE TABLE "productsupplierrefs" (
	"productsupplierrefs_product_id"	integer NOT NULL,
	"productsupplierrefs_supplierref_id"	integer NOT NULL,
	PRIMARY KEY("productsupplierrefs_product_id","productsupplierrefs_supplierref_id"),
	FOREIGN KEY("productsupplierrefs_product_id") REFERENCES "product"("product_id"),
	FOREIGN KEY("productsupplierrefs_supplierref_id") REFERENCES "supplierref"("supplierref_id")
);
DROP TABLE IF EXISTS "productsymbols";
CREATE TABLE "productsymbols" (
	"productsymbols_product_id"	integer NOT NULL,
	"productsymbols_symbol_id"	integer NOT NULL,
	PRIMARY KEY("productsymbols_product_id","productsymbols_symbol_id"),
	FOREIGN KEY("productsymbols_product_id") REFERENCES "product"("product_id"),
	FOREIGN KEY("productsymbols_symbol_id") REFERENCES "symbol"("symbol_id")
);
DROP TABLE IF EXISTS "productsynonyms";
CREATE TABLE "productsynonyms" (
	"productsynonyms_product_id"	integer NOT NULL,
	"productsynonyms_name_id"	integer NOT NULL,
	PRIMARY KEY("productsynonyms_product_id","productsynonyms_name_id"),
	FOREIGN KEY("productsynonyms_name_id") REFERENCES "name"("name_id"),
	FOREIGN KEY("productsynonyms_product_id") REFERENCES "product"("product_id")
);
DROP TABLE IF EXISTS "producttags";
CREATE TABLE "producttags" (
	"producttags_product_id"	integer NOT NULL,
	"producttags_tag_id"	integer NOT NULL,
	PRIMARY KEY("producttags_product_id","producttags_tag_id"),
	FOREIGN KEY("producttags_product_id") REFERENCES "product"("product_id"),
	FOREIGN KEY("producttags_tag_id") REFERENCES "tag"("tag_id")
);
DROP TABLE IF EXISTS "signalword";
CREATE TABLE "signalword" (
	"signalword_id"	integer,
	"signalword_label"	string NOT NULL UNIQUE,
	PRIMARY KEY("signalword_id")
);
DROP TABLE IF EXISTS "storage";
CREATE TABLE "storage" (
	"storage_id"	integer,
	"storage_creationdate"	datetime NOT NULL,
	"storage_modificationdate"	datetime NOT NULL,
	"storage_entrydate"	datetime,
	"storage_exitdate"	datetime,
	"storage_openingdate"	datetime,
	"storage_expirationdate"	datetime,
	"storage_quantity"	float,
	"storage_barecode"	text,
	"storage_comment"	text,
	"storage_reference"	text,
	"storage_batchnumber"	text,
	"storage_todestroy"	boolean DEFAULT 0,
	"storage_archive"	boolean DEFAULT 0,
	"storage_qrcode"	blob,
	"storage_concentration"	integer,
	"storage_number_of_unit"	integer,
	"storage_number_of_bag"	integer,
	"storage_number_of_carton"	integer,
	"person"	integer NOT NULL,
	"product"	integer NOT NULL,
	"storelocation"	integer NOT NULL,
	"unit_concentration"	integer,
	"unit_quantity"	integer,
	"supplier"	integer,
	"storage"	integer,
	PRIMARY KEY("storage_id"),
	FOREIGN KEY("person") REFERENCES "person"("person_id"),
	FOREIGN KEY("product") REFERENCES "product"("product_id"),
	FOREIGN KEY("storage") REFERENCES "storage"("storage_id"),
	FOREIGN KEY("storelocation") REFERENCES "storelocation"("storelocation_id"),
	FOREIGN KEY("supplier") REFERENCES "supplier"("supplier_id"),
	FOREIGN KEY("unit_concentration") REFERENCES "unit"("unit_id"),
	FOREIGN KEY("unit_quantity") REFERENCES "unit"("unit_id")
);
DROP TABLE IF EXISTS "storelocation";
CREATE TABLE "storelocation" (
	"storelocation_id"	integer,
	"storelocation_name"	string NOT NULL,
	"storelocation_color"	string,
	"storelocation_canstore"	boolean DEFAULT 0,
	"storelocation_fullpath"	string,
	"entity"	integer NOT NULL,
	"storelocation"	integer,
	PRIMARY KEY("storelocation_id"),
	FOREIGN KEY("entity") REFERENCES "entity"("entity_id"),
	FOREIGN KEY("storelocation") REFERENCES "storelocation"("storelocation_id")
);
DROP TABLE IF EXISTS "supplier";
CREATE TABLE "supplier" (
	"supplier_id"	integer,
	"supplier_label"	string NOT NULL,
	PRIMARY KEY("supplier_id")
);
DROP TABLE IF EXISTS "supplierref";
CREATE TABLE "supplierref" (
	"supplierref_id"	integer,
	"supplierref_label"	string NOT NULL,
	"supplier"	integer,
	PRIMARY KEY("supplierref_id"),
	FOREIGN KEY("supplier") REFERENCES "supplier"("supplier_id")
);
DROP TABLE IF EXISTS "symbol";
CREATE TABLE "symbol" (
	"symbol_id"	integer,
	"symbol_label"	string NOT NULL,
	"symbol_image"	string,
	PRIMARY KEY("symbol_id")
);
DROP TABLE IF EXISTS "tag";
CREATE TABLE "tag" (
	"tag_id"	integer,
	"tag_label"	string NOT NULL,
	PRIMARY KEY("tag_id")
);
DROP TABLE IF EXISTS "unit";
CREATE TABLE "unit" (
	"unit_id"	integer,
	"unit_label"	string NOT NULL UNIQUE,
	"unit_multiplier"	integer NOT NULL DEFAULT 1,
	"unit_type"	string,
	"unit"	integer,
	PRIMARY KEY("unit_id"),
	FOREIGN KEY("unit") REFERENCES "unit"("unit_id")
);
DROP TABLE IF EXISTS "welcomeannounce";
CREATE TABLE "welcomeannounce" (
	"welcomeannounce_id"	integer,
	"welcomeannounce_text"	string,
	PRIMARY KEY("welcomeannounce_id")
);
INSERT INTO "casnumber" VALUES (1,'100-00-5','C2 M2');
INSERT INTO "casnumber" VALUES (2,'100-40-3','C2');
INSERT INTO "casnumber" VALUES (3,'100-42-5','R2');
INSERT INTO "casnumber" VALUES (4,'100-44-7','C1B');
INSERT INTO "casnumber" VALUES (5,'100-63-0','C1B M2');
INSERT INTO "casnumber" VALUES (6,'10028-18-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (7,'10039-54-0','C2');
INSERT INTO "casnumber" VALUES (8,'10043-35-3','R1B');
INSERT INTO "casnumber" VALUES (9,'10046-00-1','C2');
INSERT INTO "casnumber" VALUES (10,'100683-97-4','C1B');
INSERT INTO "casnumber" VALUES (11,'100683-98-5','C1B');
INSERT INTO "casnumber" VALUES (12,'100683-99-6','C1B');
INSERT INTO "casnumber" VALUES (13,'100684-02-4','C1B');
INSERT INTO "casnumber" VALUES (14,'100684-03-5','C1B');
INSERT INTO "casnumber" VALUES (15,'100684-04-6','C1B');
INSERT INTO "casnumber" VALUES (16,'100684-05-7','C1B');
INSERT INTO "casnumber" VALUES (17,'100684-33-1','C1B');
INSERT INTO "casnumber" VALUES (18,'100684-37-5','C1B');
INSERT INTO "casnumber" VALUES (19,'100684-38-6','C1B');
INSERT INTO "casnumber" VALUES (20,'100684-49-9','C1B');
INSERT INTO "casnumber" VALUES (21,'100684-51-3','C1B');
INSERT INTO "casnumber" VALUES (22,'100801-63-6','C1B M1B');
INSERT INTO "casnumber" VALUES (23,'100801-65-8','C1B M1B');
INSERT INTO "casnumber" VALUES (24,'100801-66-9','C1B M1B');
INSERT INTO "casnumber" VALUES (25,'100988-63-4','M2');
INSERT INTO "casnumber" VALUES (26,'101-14-4','C1B');
INSERT INTO "casnumber" VALUES (27,'101-21-3','C2');
INSERT INTO "casnumber" VALUES (28,'101-61-1','C1B');
INSERT INTO "casnumber" VALUES (29,'101-68-8','C2');
INSERT INTO "casnumber" VALUES (30,'101-77-9','C1B M2');
INSERT INTO "casnumber" VALUES (31,'101-80-4','C1B M1B R2');
INSERT INTO "casnumber" VALUES (32,'101-90-6','C2 M2');
INSERT INTO "casnumber" VALUES (33,'10101-96-9','C1A');
INSERT INTO "casnumber" VALUES (34,'10108-64-2','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (35,'101205-02-1','R2');
INSERT INTO "casnumber" VALUES (36,'10124-36-4','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (37,'10124-43-3','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (38,'101316-45-4','C1B');
INSERT INTO "casnumber" VALUES (39,'101316-49-8','C1B');
INSERT INTO "casnumber" VALUES (40,'101316-56-7','C1B M1B');
INSERT INTO "casnumber" VALUES (41,'101316-57-8','C1B');
INSERT INTO "casnumber" VALUES (42,'101316-59-0','C1B');
INSERT INTO "casnumber" VALUES (43,'101316-62-5','C1B M1B');
INSERT INTO "casnumber" VALUES (44,'101316-63-6','C1B M1B');
INSERT INTO "casnumber" VALUES (45,'101316-66-9','C1B M1B');
INSERT INTO "casnumber" VALUES (46,'101316-67-0','C1B M1B');
INSERT INTO "casnumber" VALUES (47,'101316-69-2','C1B');
INSERT INTO "casnumber" VALUES (48,'101316-70-5','C1B');
INSERT INTO "casnumber" VALUES (49,'101316-71-6','C1B');
INSERT INTO "casnumber" VALUES (50,'101316-72-7','C1B');
INSERT INTO "casnumber" VALUES (51,'101316-76-1','C1B M1B');
INSERT INTO "casnumber" VALUES (52,'101316-83-0','C1A');
INSERT INTO "casnumber" VALUES (53,'101316-84-1','C1A');
INSERT INTO "casnumber" VALUES (54,'101316-85-2','C1B');
INSERT INTO "casnumber" VALUES (55,'101316-86-3','C1B M1B');
INSERT INTO "casnumber" VALUES (56,'101316-87-4','C1B M1B');
INSERT INTO "casnumber" VALUES (57,'10141-05-6','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (58,'101463-69-8','LACT');
INSERT INTO "casnumber" VALUES (59,'101631-14-5','C1B');
INSERT INTO "casnumber" VALUES (60,'101631-20-3','C1B M1B');
INSERT INTO "casnumber" VALUES (61,'101794-74-5','C1B');
INSERT INTO "casnumber" VALUES (62,'101794-75-6','C1B');
INSERT INTO "casnumber" VALUES (63,'101794-76-7','C1B');
INSERT INTO "casnumber" VALUES (64,'101794-90-5','C1B M1B');
INSERT INTO "casnumber" VALUES (65,'101794-91-6','C1B M1B');
INSERT INTO "casnumber" VALUES (66,'101794-97-2','C1B M1B');
INSERT INTO "casnumber" VALUES (67,'101795-01-1','C1B M1B');
INSERT INTO "casnumber" VALUES (68,'101896-26-8','C1B M1B');
INSERT INTO "casnumber" VALUES (69,'101896-27-9','C1B M1B');
INSERT INTO "casnumber" VALUES (70,'101896-28-0','C1B M1B');
INSERT INTO "casnumber" VALUES (71,'102-06-7','R2');
INSERT INTO "casnumber" VALUES (72,'102110-14-5','C1B M1B');
INSERT INTO "casnumber" VALUES (73,'102110-15-6','C1B M1B');
INSERT INTO "casnumber" VALUES (74,'102110-55-4','C1B M1B');
INSERT INTO "casnumber" VALUES (75,'1024-57-3','C2');
INSERT INTO "casnumber" VALUES (76,'103-33-3','C1B M2');
INSERT INTO "casnumber" VALUES (77,'103112-35-2','C1B');
INSERT INTO "casnumber" VALUES (78,'103122-66-3','C1B M1B');
INSERT INTO "casnumber" VALUES (79,'10325-94-7','C1B M1B');
INSERT INTO "casnumber" VALUES (80,'10332-33-9','R1B');
INSERT INTO "casnumber" VALUES (81,'103361-09-7','R1B');
INSERT INTO "casnumber" VALUES (82,'10381-36-9','C1A');
INSERT INTO "casnumber" VALUES (83,'104-91-6','M2');
INSERT INTO "casnumber" VALUES (84,'104653-34-1','R1B');
INSERT INTO "casnumber" VALUES (85,'10486-00-7','R1B');
INSERT INTO "casnumber" VALUES (86,'105024-66-6','R1B');
INSERT INTO "casnumber" VALUES (87,'10588-01-9','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (88,'106-46-7','C2');
INSERT INTO "casnumber" VALUES (89,'106-47-8','C1B');
INSERT INTO "casnumber" VALUES (90,'106-49-0','C2');
INSERT INTO "casnumber" VALUES (91,'106-87-6','C2');
INSERT INTO "casnumber" VALUES (92,'106-88-7','C2');
INSERT INTO "casnumber" VALUES (93,'106-89-8','C1B');
INSERT INTO "casnumber" VALUES (94,'106-91-2','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (95,'106-92-3','C2 M2 R2');
INSERT INTO "casnumber" VALUES (96,'106-93-4','C1B');
INSERT INTO "casnumber" VALUES (97,'106-94-5','R1B');
INSERT INTO "casnumber" VALUES (98,'106-97-8','C1A M1B');
INSERT INTO "casnumber" VALUES (99,'106-99-0','C1A M1B');
INSERT INTO "casnumber" VALUES (100,'10605-21-7','M1B R1B');
INSERT INTO "casnumber" VALUES (101,'107-05-1','C2 M2');
INSERT INTO "casnumber" VALUES (102,'107-06-2','C1B');
INSERT INTO "casnumber" VALUES (103,'107-13-1','C1B');
INSERT INTO "casnumber" VALUES (104,'107-20-0','C2');
INSERT INTO "casnumber" VALUES (105,'107-22-2','M2');
INSERT INTO "casnumber" VALUES (106,'107-30-2','C1A');
INSERT INTO "casnumber" VALUES (107,'107534-96-3','R2');
INSERT INTO "casnumber" VALUES (108,'108-05-4','C2');
INSERT INTO "casnumber" VALUES (109,'108-45-2','M2');
INSERT INTO "casnumber" VALUES (110,'108-88-3','R2');
INSERT INTO "casnumber" VALUES (111,'108-91-8','R2');
INSERT INTO "casnumber" VALUES (112,'108-95-2','M2');
INSERT INTO "casnumber" VALUES (113,'108225-03-2','C1B');
INSERT INTO "casnumber" VALUES (114,'109-86-4','R1B');
INSERT INTO "casnumber" VALUES (115,'109-99-9','C2');
INSERT INTO "casnumber" VALUES (116,'110-00-9','C1B M2');
INSERT INTO "casnumber" VALUES (117,'110-05-4','M2');
INSERT INTO "casnumber" VALUES (118,'110-49-6','R1B');
INSERT INTO "casnumber" VALUES (119,'110-54-3','R2');
INSERT INTO "casnumber" VALUES (120,'110-71-4','R1B');
INSERT INTO "casnumber" VALUES (121,'110-80-5','R1B');
INSERT INTO "casnumber" VALUES (122,'110-85-0','R2');
INSERT INTO "casnumber" VALUES (123,'110-88-3','R2');
INSERT INTO "casnumber" VALUES (124,'110235-47-7','C2');
INSERT INTO "casnumber" VALUES (125,'11099-02-8','C1A');
INSERT INTO "casnumber" VALUES (126,'111-15-9','R1B');
INSERT INTO "casnumber" VALUES (127,'111-41-1','R1B');
INSERT INTO "casnumber" VALUES (128,'111-44-4','C2');
INSERT INTO "casnumber" VALUES (129,'111-77-3','R2');
INSERT INTO "casnumber" VALUES (130,'111-96-6','R1B');
INSERT INTO "casnumber" VALUES (131,'11113-50-1','R1B');
INSERT INTO "casnumber" VALUES (132,'11113-74-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (133,'11113-75-0','C1A M2');
INSERT INTO "casnumber" VALUES (134,'11132-10-8','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (135,'11138-47-9','R1B');
INSERT INTO "casnumber" VALUES (136,'1116-54-7','C1B');
INSERT INTO "casnumber" VALUES (137,'111988-49-9','C2 R1B');
INSERT INTO "casnumber" VALUES (138,'112-49-2','R1B');
INSERT INTO "casnumber" VALUES (139,'1120-71-4','C1B');
INSERT INTO "casnumber" VALUES (140,'114565-66-1','C2');
INSERT INTO "casnumber" VALUES (141,'115-96-8','C2 R1B');
INSERT INTO "casnumber" VALUES (142,'115662-06-1','R2');
INSERT INTO "casnumber" VALUES (143,'117-81-7','R1B');
INSERT INTO "casnumber" VALUES (144,'117-82-8','R1B');
INSERT INTO "casnumber" VALUES (145,'118-74-1','C1B');
INSERT INTO "casnumber" VALUES (146,'118134-30-8','R2');
INSERT INTO "casnumber" VALUES (147,'118612-00-3','C2');
INSERT INTO "casnumber" VALUES (148,'118658-99-4','C1B');
INSERT INTO "casnumber" VALUES (149,'119-90-4','C1B');
INSERT INTO "casnumber" VALUES (150,'119-93-7','C1B');
INSERT INTO "casnumber" VALUES (151,'119738-06-6','M2 R1B');
INSERT INTO "casnumber" VALUES (152,'120-32-1','C2 R2');
INSERT INTO "casnumber" VALUES (153,'120-71-8','C1B');
INSERT INTO "casnumber" VALUES (154,'12001-28-4','C1A');
INSERT INTO "casnumber" VALUES (155,'12001-29-5','C1A');
INSERT INTO "casnumber" VALUES (156,'12004-35-2','C1A');
INSERT INTO "casnumber" VALUES (157,'12007-00-0','C1A');
INSERT INTO "casnumber" VALUES (158,'12007-01-1','C1A');
INSERT INTO "casnumber" VALUES (159,'12007-02-2','C1A');
INSERT INTO "casnumber" VALUES (160,'12008-41-2','R1B');
INSERT INTO "casnumber" VALUES (161,'120187-29-3','M2');
INSERT INTO "casnumber" VALUES (162,'12031-65-1','C1A');
INSERT INTO "casnumber" VALUES (163,'12035-36-8','C1A');
INSERT INTO "casnumber" VALUES (164,'12035-38-0','C1A');
INSERT INTO "casnumber" VALUES (165,'12035-39-1','C1A');
INSERT INTO "casnumber" VALUES (166,'12035-64-2','C1A');
INSERT INTO "casnumber" VALUES (167,'12035-71-1','C1A M2');
INSERT INTO "casnumber" VALUES (168,'12035-72-2','C1A M2');
INSERT INTO "casnumber" VALUES (169,'12040-72-1','R1B');
INSERT INTO "casnumber" VALUES (170,'12054-48-7','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (171,'12056-51-8','C2');
INSERT INTO "casnumber" VALUES (172,'12059-14-2','C1A');
INSERT INTO "casnumber" VALUES (173,'12068-61-0','C1A');
INSERT INTO "casnumber" VALUES (174,'121-14-2','C1B M2 R2');
INSERT INTO "casnumber" VALUES (175,'121-69-7','C2');
INSERT INTO "casnumber" VALUES (176,'121158-58-5','R1B');
INSERT INTO "casnumber" VALUES (177,'12137-12-1','C1A');
INSERT INTO "casnumber" VALUES (178,'12142-88-0','C1A');
INSERT INTO "casnumber" VALUES (179,'121575-60-8','C1B');
INSERT INTO "casnumber" VALUES (180,'121620-46-0','C1B M1B');
INSERT INTO "casnumber" VALUES (181,'121620-47-1','C1B M1B');
INSERT INTO "casnumber" VALUES (182,'121620-48-2','C1B M1B');
INSERT INTO "casnumber" VALUES (183,'12172-73-5','C1A');
INSERT INTO "casnumber" VALUES (184,'12179-04-3','R1B');
INSERT INTO "casnumber" VALUES (185,'122-34-9','C2');
INSERT INTO "casnumber" VALUES (186,'122-60-1','C1B M2');
INSERT INTO "casnumber" VALUES (187,'122-66-7','C1B');
INSERT INTO "casnumber" VALUES (188,'12201-89-7','C1A');
INSERT INTO "casnumber" VALUES (189,'122070-78-4','C1B');
INSERT INTO "casnumber" VALUES (190,'122070-79-5','C1B M1B');
INSERT INTO "casnumber" VALUES (191,'122070-80-8','C1B M1B');
INSERT INTO "casnumber" VALUES (192,'122384-77-4','C1B');
INSERT INTO "casnumber" VALUES (193,'122384-78-5','C1B M1B');
INSERT INTO "casnumber" VALUES (194,'12267-73-1','R1B');
INSERT INTO "casnumber" VALUES (195,'12280-03-4','R1B');
INSERT INTO "casnumber" VALUES (196,'123-30-8','M2');
INSERT INTO "casnumber" VALUES (197,'123-31-9','C2 M2');
INSERT INTO "casnumber" VALUES (198,'123-39-7','R1B');
INSERT INTO "casnumber" VALUES (199,'123-73-9','M2');
INSERT INTO "casnumber" VALUES (200,'123-91-1','C2');
INSERT INTO "casnumber" VALUES (201,'123312-89-0','C2');
INSERT INTO "casnumber" VALUES (202,'1239-45-8','M2');
INSERT INTO "casnumber" VALUES (203,'12427-38-2','R2');
INSERT INTO "casnumber" VALUES (204,'125051-32-3','R2');
INSERT INTO "casnumber" VALUES (205,'12510-42-8','C1A');
INSERT INTO "casnumber" VALUES (206,'125116-23-6','R2');
INSERT INTO "casnumber" VALUES (207,'12519-85-6','C1A');
INSERT INTO "casnumber" VALUES (208,'126-73-8','C2');
INSERT INTO "casnumber" VALUES (209,'126-99-8','C1B');
INSERT INTO "casnumber" VALUES (210,'12607-70-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (211,'12619-90-8','C1A');
INSERT INTO "casnumber" VALUES (212,'12653-76-8','C1A');
INSERT INTO "casnumber" VALUES (213,'126535-15-7','C2');
INSERT INTO "casnumber" VALUES (214,'12656-85-8','C1B R1A');
INSERT INTO "casnumber" VALUES (215,'12673-58-4','C1A');
INSERT INTO "casnumber" VALUES (216,'127-18-4','C2');
INSERT INTO "casnumber" VALUES (217,'127-19-5','R1B');
INSERT INTO "casnumber" VALUES (218,'12737-30-3','C1A');
INSERT INTO "casnumber" VALUES (219,'129-73-7','C2 M2');
INSERT INTO "casnumber" VALUES (220,'1303-00-0','C1B R1B');
INSERT INTO "casnumber" VALUES (221,'1303-28-2','C1A');
INSERT INTO "casnumber" VALUES (222,'1303-86-2','R1B');
INSERT INTO "casnumber" VALUES (223,'1303-96-4','R1B');
INSERT INTO "casnumber" VALUES (224,'130328-20-0','R2');
INSERT INTO "casnumber" VALUES (225,'1304-56-9','C1B');
INSERT INTO "casnumber" VALUES (226,'1306-19-0','C1B M2 R2');
INSERT INTO "casnumber" VALUES (227,'1306-23-6','C1B M2 R2');
INSERT INTO "casnumber" VALUES (228,'130728-76-6','M2');
INSERT INTO "casnumber" VALUES (229,'1309-64-4','C2');
INSERT INTO "casnumber" VALUES (230,'131-18-0','R1B');
INSERT INTO "casnumber" VALUES (231,'131-52-2','C2');
INSERT INTO "casnumber" VALUES (232,'1313-27-5','C2');
INSERT INTO "casnumber" VALUES (233,'1313-99-1','C1A');
INSERT INTO "casnumber" VALUES (234,'13138-45-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (235,'1314-04-1','C1A M2');
INSERT INTO "casnumber" VALUES (236,'1314-05-2','C1A');
INSERT INTO "casnumber" VALUES (237,'1314-06-3','C1A');
INSERT INTO "casnumber" VALUES (238,'1314-62-1','M2 R2');
INSERT INTO "casnumber" VALUES (239,'13171-21-6','M2');
INSERT INTO "casnumber" VALUES (240,'132-32-1','C1B');
INSERT INTO "casnumber" VALUES (241,'132207-32-0','C1A');
INSERT INTO "casnumber" VALUES (242,'1327-53-3','C1A');
INSERT INTO "casnumber" VALUES (243,'133-06-2','C2');
INSERT INTO "casnumber" VALUES (244,'133-07-3','C2');
INSERT INTO "casnumber" VALUES (245,'1330-43-4','R1B');
INSERT INTO "casnumber" VALUES (246,'1333-82-0','C1A M1B R2');
INSERT INTO "casnumber" VALUES (247,'1335-32-6','C2 R1A');
INSERT INTO "casnumber" VALUES (248,'13360-57-1','C1B');
INSERT INTO "casnumber" VALUES (249,'133855-98-8','C2 R1B');
INSERT INTO "casnumber" VALUES (250,'13424-46-9','R1A');
INSERT INTO "casnumber" VALUES (251,'1344-37-2','C1B R1A');
INSERT INTO "casnumber" VALUES (252,'13462-88-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (253,'13462-90-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (254,'13463-39-3','C2 R1B');
INSERT INTO "casnumber" VALUES (255,'13465-08-2','C2');
INSERT INTO "casnumber" VALUES (256,'13477-70-8','C1A');
INSERT INTO "casnumber" VALUES (257,'135-88-6','C2');
INSERT INTO "casnumber" VALUES (258,'13517-20-9','R1B');
INSERT INTO "casnumber" VALUES (259,'13595-25-0','R2');
INSERT INTO "casnumber" VALUES (260,'13637-71-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (261,'13654-40-5','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (262,'13674-87-8','C2');
INSERT INTO "casnumber" VALUES (263,'13689-92-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (264,'137-17-7','C1B');
INSERT INTO "casnumber" VALUES (265,'13765-19-0','C1B');
INSERT INTO "casnumber" VALUES (266,'13770-89-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (267,'13775-54-7','C1A');
INSERT INTO "casnumber" VALUES (268,'138164-12-2','R2');
INSERT INTO "casnumber" VALUES (269,'13840-56-7','R1B');
INSERT INTO "casnumber" VALUES (270,'13842-46-1','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (271,'138526-69-9','C2');
INSERT INTO "casnumber" VALUES (272,'139-40-2','C2');
INSERT INTO "casnumber" VALUES (273,'139-65-1','C1B');
INSERT INTO "casnumber" VALUES (274,'139001-49-3','C2 R2');
INSERT INTO "casnumber" VALUES (275,'139528-85-1','C2');
INSERT INTO "casnumber" VALUES (276,'140-41-0','C2');
INSERT INTO "casnumber" VALUES (277,'140698-96-0','C2');
INSERT INTO "casnumber" VALUES (278,'141112-29-0','R2');
INSERT INTO "casnumber" VALUES (279,'14177-51-6','C1A');
INSERT INTO "casnumber" VALUES (280,'14177-55-0','C1A');
INSERT INTO "casnumber" VALUES (281,'142-64-3','R2');
INSERT INTO "casnumber" VALUES (282,'1420-07-1','R1B');
INSERT INTO "casnumber" VALUES (283,'14216-75-2','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (284,'142891-20-1','C2');
INSERT INTO "casnumber" VALUES (285,'143-50-0','C2');
INSERT INTO "casnumber" VALUES (286,'14332-34-4','C1A');
INSERT INTO "casnumber" VALUES (287,'143322-57-0','R2');
INSERT INTO "casnumber" VALUES (288,'143390-89-0','C2');
INSERT INTO "casnumber" VALUES (289,'143860-04-2','R1B');
INSERT INTO "casnumber" VALUES (290,'144177-62-8','R2');
INSERT INTO "casnumber" VALUES (291,'14448-18-1','C1A');
INSERT INTO "casnumber" VALUES (292,'14507-36-9','C1A');
INSERT INTO "casnumber" VALUES (293,'14550-87-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (294,'1464-53-5','C1B M1B');
INSERT INTO "casnumber" VALUES (295,'14708-14-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (296,'14721-18-7','C1A');
INSERT INTO "casnumber" VALUES (297,'148-24-3','R1B');
INSERT INTO "casnumber" VALUES (298,'14816-18-3','R2');
INSERT INTO "casnumber" VALUES (299,'1484-13-5','M2');
INSERT INTO "casnumber" VALUES (300,'14874-78-3','C1A');
INSERT INTO "casnumber" VALUES (301,'149-57-5','R2');
INSERT INTO "casnumber" VALUES (302,'149591-38-8','R2');
INSERT INTO "casnumber" VALUES (303,'14977-61-8','C1B M1B');
INSERT INTO "casnumber" VALUES (304,'149961-52-4','C2 R2');
INSERT INTO "casnumber" VALUES (305,'149979-41-9','C2 R2');
INSERT INTO "casnumber" VALUES (306,'14998-37-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (307,'150-68-5','C2');
INSERT INTO "casnumber" VALUES (308,'15060-62-5','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (309,'151-56-4','C1B M1B');
INSERT INTO "casnumber" VALUES (310,'15120-21-5','R1B');
INSERT INTO "casnumber" VALUES (311,'15159-40-7','C2');
INSERT INTO "casnumber" VALUES (312,'151798-26-4','R1B');
INSERT INTO "casnumber" VALUES (313,'151882-81-4','C2');
INSERT INTO "casnumber" VALUES (314,'15245-44-0','R1A');
INSERT INTO "casnumber" VALUES (315,'15375-21-0','R2');
INSERT INTO "casnumber" VALUES (316,'15545-48-9','C2 R2');
INSERT INTO "casnumber" VALUES (317,'15571-58-1','R1B');
INSERT INTO "casnumber" VALUES (318,'15586-38-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (319,'156-43-4','M2');
INSERT INTO "casnumber" VALUES (320,'15606-95-8','C1A');
INSERT INTO "casnumber" VALUES (321,'156145-66-3','R2');
INSERT INTO "casnumber" VALUES (322,'15699-18-0','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (323,'15780-33-3','C1A');
INSERT INTO "casnumber" VALUES (324,'1582-09-8','C2');
INSERT INTO "casnumber" VALUES (325,'15843-02-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (326,'15851-52-2','C1A');
INSERT INTO "casnumber" VALUES (327,'15852-21-8','C1A');
INSERT INTO "casnumber" VALUES (328,'158894-67-8','C2');
INSERT INTO "casnumber" VALUES (329,'1589-47-5','R1B');
INSERT INTO "casnumber" VALUES (330,'1593-77-7','R2');
INSERT INTO "casnumber" VALUES (331,'15972-60-8','C2');
INSERT INTO "casnumber" VALUES (332,'159939-85-2','R2');
INSERT INTO "casnumber" VALUES (333,'16039-61-5','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (334,'16071-86-6','C1B');
INSERT INTO "casnumber" VALUES (335,'16083-14-0','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (336,'16118-49-3','C2 R1B');
INSERT INTO "casnumber" VALUES (337,'16337-84-1','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (338,'163879-69-4','R2');
INSERT INTO "casnumber" VALUES (339,'164058-22-4','C1B');
INSERT INTO "casnumber" VALUES (340,'166242-53-1','C2');
INSERT INTO "casnumber" VALUES (341,'1671-49-4','R2');
INSERT INTO "casnumber" VALUES (342,'16812-54-7','C1A M2');
INSERT INTO "casnumber" VALUES (343,'1689-83-4','R2');
INSERT INTO "casnumber" VALUES (344,'1689-84-5','R2');
INSERT INTO "casnumber" VALUES (345,'1689-99-2','R2');
INSERT INTO "casnumber" VALUES (346,'1694-09-3','C2');
INSERT INTO "casnumber" VALUES (347,'17010-21-8','C2');
INSERT INTO "casnumber" VALUES (348,'17169-61-8','C1A');
INSERT INTO "casnumber" VALUES (349,'17570-76-2','R1A');
INSERT INTO "casnumber" VALUES (350,'1763-23-1','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (351,'17630-75-0','R2');
INSERT INTO "casnumber" VALUES (352,'17804-35-2','M1B R1B');
INSERT INTO "casnumber" VALUES (353,'18283-82-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (354,'183196-57-8','R1B');
INSERT INTO "casnumber" VALUES (355,'1836-75-5','C1B R1B');
INSERT INTO "casnumber" VALUES (356,'18718-11-1','C1A');
INSERT INTO "casnumber" VALUES (357,'18721-51-2','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (358,'189278-12-4','C2');
INSERT INTO "casnumber" VALUES (359,'1897-45-6','C2');
INSERT INTO "casnumber" VALUES (360,'19098-16-9','C2');
INSERT INTO "casnumber" VALUES (361,'192-97-2','C1B');
INSERT INTO "casnumber" VALUES (362,'1937-37-7','C1B R2');
INSERT INTO "casnumber" VALUES (363,'19372-20-4','C1A');
INSERT INTO "casnumber" VALUES (364,'19398-06-2','C2');
INSERT INTO "casnumber" VALUES (365,'194-55-6','R2 LACT');
INSERT INTO "casnumber" VALUES (366,'1951-97-9','R2');
INSERT INTO "casnumber" VALUES (367,'19750-95-9','C2');
INSERT INTO "casnumber" VALUES (368,'19900-65-3','C2');
INSERT INTO "casnumber" VALUES (369,'199327-61-2','R1B');
INSERT INTO "casnumber" VALUES (370,'20108-78-5','R2');
INSERT INTO "casnumber" VALUES (371,'202197-26-0','M2');
INSERT INTO "casnumber" VALUES (372,'203313-25-1','R2');
INSERT INTO "casnumber" VALUES (373,'2040-90-6','M1B R2');
INSERT INTO "casnumber" VALUES (374,'205-82-3','C1B');
INSERT INTO "casnumber" VALUES (375,'205-99-2','C1B');
INSERT INTO "casnumber" VALUES (376,'20543-06-0','C1A');
INSERT INTO "casnumber" VALUES (377,'207-08-9','C1B');
INSERT INTO "casnumber" VALUES (378,'20845-01-6','C2');
INSERT INTO "casnumber" VALUES (379,'21041-95-2','C1B M1B');
INSERT INTO "casnumber" VALUES (380,'21049-39-8','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (381,'210555-94-5','R1B');
INSERT INTO "casnumber" VALUES (382,'21136-70-9','C1A');
INSERT INTO "casnumber" VALUES (383,'2122-19-2','R2');
INSERT INTO "casnumber" VALUES (384,'214353-17-0','C1B');
INSERT INTO "casnumber" VALUES (385,'21436-97-5','C1B');
INSERT INTO "casnumber" VALUES (386,'2164-08-1','C2');
INSERT INTO "casnumber" VALUES (387,'21784-78-1','C1A');
INSERT INTO "casnumber" VALUES (388,'218-01-9','C1B M2');
INSERT INTO "casnumber" VALUES (389,'2186-24-5','M2');
INSERT INTO "casnumber" VALUES (390,'2186-25-6','M2');
INSERT INTO "casnumber" VALUES (391,'220444-73-5','C2');
INSERT INTO "casnumber" VALUES (392,'2210-79-9','M2');
INSERT INTO "casnumber" VALUES (393,'2212-67-1','C2 R2');
INSERT INTO "casnumber" VALUES (394,'221354-37-6','R2');
INSERT INTO "casnumber" VALUES (395,'2223-95-2','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (396,'22398-80-7','C1B R2');
INSERT INTO "casnumber" VALUES (397,'2243-62-1','C2');
INSERT INTO "casnumber" VALUES (398,'22605-92-1','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (399,'2303-16-4','C2');
INSERT INTO "casnumber" VALUES (400,'23085-60-1','R2');
INSERT INTO "casnumber" VALUES (401,'23103-98-2','C2');
INSERT INTO "casnumber" VALUES (402,'2312-35-8','C2');
INSERT INTO "casnumber" VALUES (403,'2314-97-8','M2');
INSERT INTO "casnumber" VALUES (404,'23564-05-8','M2');
INSERT INTO "casnumber" VALUES (405,'2385-85-5','C2 R2 LACT');
INSERT INTO "casnumber" VALUES (406,'23950-58-5','C2');
INSERT INTO "casnumber" VALUES (407,'2425-06-1','C1B');
INSERT INTO "casnumber" VALUES (408,'2426-08-6','C2 M2');
INSERT INTO "casnumber" VALUES (409,'2431-50-7','C2');
INSERT INTO "casnumber" VALUES (410,'2437-29-8','R2');
INSERT INTO "casnumber" VALUES (411,'2439-01-2','R2');
INSERT INTO "casnumber" VALUES (412,'2451-62-9','M1B');
INSERT INTO "casnumber" VALUES (413,'24602-86-6','R1B');
INSERT INTO "casnumber" VALUES (414,'24613-89-6','C1B');
INSERT INTO "casnumber" VALUES (415,'2475-45-8','C1B');
INSERT INTO "casnumber" VALUES (416,'25154-52-3','R2');
INSERT INTO "casnumber" VALUES (417,'25155-23-1','R1B');
INSERT INTO "casnumber" VALUES (418,'25321-14-6','C1B M2 R2');
INSERT INTO "casnumber" VALUES (419,'2536-05-2','C2');
INSERT INTO "casnumber" VALUES (420,'25383-07-7','R2');
INSERT INTO "casnumber" VALUES (421,'25637-99-4','R2 LACT');
INSERT INTO "casnumber" VALUES (422,'25808-74-6','R1A');
INSERT INTO "casnumber" VALUES (423,'2593-15-9','C2');
INSERT INTO "casnumber" VALUES (424,'2602-46-2','C1B R2');
INSERT INTO "casnumber" VALUES (425,'26043-11-8','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (426,'26157-73-3','M2');
INSERT INTO "casnumber" VALUES (427,'26447-14-3','M2');
INSERT INTO "casnumber" VALUES (428,'26447-40-5','C2');
INSERT INTO "casnumber" VALUES (429,'26471-62-5','C2');
INSERT INTO "casnumber" VALUES (430,'2687-91-4','R1B');
INSERT INTO "casnumber" VALUES (431,'27016-75-7','C1A');
INSERT INTO "casnumber" VALUES (432,'27083-27-8','C2');
INSERT INTO "casnumber" VALUES (433,'27140-08-5','C1B M2');
INSERT INTO "casnumber" VALUES (434,'27366-72-9','R1B');
INSERT INTO "casnumber" VALUES (435,'27610-48-6','M2');
INSERT INTO "casnumber" VALUES (436,'27637-46-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (437,'2795-39-3','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (438,'2832-40-8','C2');
INSERT INTO "casnumber" VALUES (439,'28772-56-7','R1B');
INSERT INTO "casnumber" VALUES (440,'288-32-4','R1B');
INSERT INTO "casnumber" VALUES (441,'288-88-0','R2');
INSERT INTO "casnumber" VALUES (442,'29081-56-9','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (443,'29317-63-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (444,'29457-72-5','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (445,'301-04-2','R1A');
INSERT INTO "casnumber" VALUES (446,'302-01-2','C1B');
INSERT INTO "casnumber" VALUES (447,'302-97-6','R2');
INSERT INTO "casnumber" VALUES (448,'3033-77-0','C1B M2 R2');
INSERT INTO "casnumber" VALUES (449,'309-00-2','C2');
INSERT INTO "casnumber" VALUES (450,'3108-42-7','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (451,'3165-93-3','C1B M2');
INSERT INTO "casnumber" VALUES (452,'31717-87-0','R2');
INSERT INTO "casnumber" VALUES (453,'31748-25-1','C1A');
INSERT INTO "casnumber" VALUES (454,'32289-58-0','C2');
INSERT INTO "casnumber" VALUES (455,'32534-81-9','LACT');
INSERT INTO "casnumber" VALUES (456,'32536-52-0','R1B');
INSERT INTO "casnumber" VALUES (457,'330-54-1','C2');
INSERT INTO "casnumber" VALUES (458,'330-55-2','C2 R1B');
INSERT INTO "casnumber" VALUES (459,'3327-22-8','C2');
INSERT INTO "casnumber" VALUES (460,'3333-67-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (461,'334-88-3','C1B');
INSERT INTO "casnumber" VALUES (462,'3349-06-2','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (463,'3349-08-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (464,'335-67-1','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (465,'335-76-2','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (466,'335104-84-2','R2');
INSERT INTO "casnumber" VALUES (467,'34123-59-6','C2');
INSERT INTO "casnumber" VALUES (468,'34256-82-1','C2 R2');
INSERT INTO "casnumber" VALUES (469,'34492-97-2','C1A');
INSERT INTO "casnumber" VALUES (470,'35554-44-0','C2');
INSERT INTO "casnumber" VALUES (471,'36026-88-7','C1A');
INSERT INTO "casnumber" VALUES (472,'36341-27-2','C1A');
INSERT INTO "casnumber" VALUES (473,'36734-19-7','C2');
INSERT INTO "casnumber" VALUES (474,'3691-35-8','R1B');
INSERT INTO "casnumber" VALUES (475,'3724-43-4','R1B');
INSERT INTO "casnumber" VALUES (476,'37244-98-7','R1B');
INSERT INTO "casnumber" VALUES (477,'373-02-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (478,'37321-15-6','C1A');
INSERT INTO "casnumber" VALUES (479,'375-95-1','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (480,'37894-46-5','R1B');
INSERT INTO "casnumber" VALUES (481,'3825-26-1','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (482,'3830-45-3','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (483,'3861-47-0','R2');
INSERT INTO "casnumber" VALUES (484,'3878-19-1','C2');
INSERT INTO "casnumber" VALUES (485,'3906-55-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (486,'39156-41-7','C1B M2');
INSERT INTO "casnumber" VALUES (487,'39300-45-3','R1B');
INSERT INTO "casnumber" VALUES (488,'39807-15-3','R2');
INSERT INTO "casnumber" VALUES (489,'39819-65-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (490,'399-95-1','C1B');
INSERT INTO "casnumber" VALUES (491,'40722-80-3','C1B M1B');
INSERT INTO "casnumber" VALUES (492,'41107-56-6','M2');
INSERT INTO "casnumber" VALUES (493,'41483-43-6','C2');
INSERT INTO "casnumber" VALUES (494,'4149-60-4','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (495,'4170-30-3','M2');
INSERT INTO "casnumber" VALUES (496,'420-04-2','C2 R2');
INSERT INTO "casnumber" VALUES (497,'4454-16-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (498,'4464-23-7','C2');
INSERT INTO "casnumber" VALUES (499,'485-31-4','R1B');
INSERT INTO "casnumber" VALUES (500,'492-80-8','C2');
INSERT INTO "casnumber" VALUES (501,'495-54-5','M2');
INSERT INTO "casnumber" VALUES (502,'4995-91-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (503,'50-00-0','C1B M2');
INSERT INTO "casnumber" VALUES (504,'50-29-3','C2');
INSERT INTO "casnumber" VALUES (505,'50-32-8','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (506,'50471-44-8','C2 R1B');
INSERT INTO "casnumber" VALUES (507,'5064-31-3','C2');
INSERT INTO "casnumber" VALUES (508,'51-79-6','C1B');
INSERT INTO "casnumber" VALUES (509,'51085-52-0','C2');
INSERT INTO "casnumber" VALUES (510,'51229-78-8','R2');
INSERT INTO "casnumber" VALUES (511,'513-78-0','C1B M1B');
INSERT INTO "casnumber" VALUES (512,'513-79-1','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (513,'5146-66-7','M1B');
INSERT INTO "casnumber" VALUES (514,'51594-55-9','C1B');
INSERT INTO "casnumber" VALUES (515,'51818-56-5','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (516,'52033-74-6','C1B M2');
INSERT INTO "casnumber" VALUES (517,'5216-25-1','C1B R2');
INSERT INTO "casnumber" VALUES (518,'52234-82-9','M2');
INSERT INTO "casnumber" VALUES (519,'52502-12-2','C1A');
INSERT INTO "casnumber" VALUES (520,'52625-25-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (521,'53-70-3','C1B');
INSERT INTO "casnumber" VALUES (522,'531-85-1','C1A');
INSERT INTO "casnumber" VALUES (523,'531-86-2','C1A');
INSERT INTO "casnumber" VALUES (524,'532-82-1','M2');
INSERT INTO "casnumber" VALUES (525,'534-52-1','M2');
INSERT INTO "casnumber" VALUES (526,'53933-48-5','C2');
INSERT INTO "casnumber" VALUES (527,'540-23-8','C2');
INSERT INTO "casnumber" VALUES (528,'540-25-0','C2');
INSERT INTO "casnumber" VALUES (529,'540-73-8','C1B');
INSERT INTO "casnumber" VALUES (530,'5406-86-0','R2');
INSERT INTO "casnumber" VALUES (531,'541-69-5','M2');
INSERT INTO "casnumber" VALUES (532,'542-56-3','C1B M2');
INSERT INTO "casnumber" VALUES (533,'542-83-6','C2');
INSERT INTO "casnumber" VALUES (534,'542-88-1','C1A');
INSERT INTO "casnumber" VALUES (535,'547-67-1','C1A');
INSERT INTO "casnumber" VALUES (536,'5470-11-1','C2');
INSERT INTO "casnumber" VALUES (537,'548-62-9','C1B');
INSERT INTO "casnumber" VALUES (538,'55-38-9','M2');
INSERT INTO "casnumber" VALUES (539,'55219-65-3','R1B LACT');
INSERT INTO "casnumber" VALUES (540,'553-00-4','C1A');
INSERT INTO "casnumber" VALUES (541,'553-71-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (542,'5543-57-7','R1A');
INSERT INTO "casnumber" VALUES (543,'5543-58-8','R1A');
INSERT INTO "casnumber" VALUES (544,'556-52-5','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (545,'556-67-2','R2');
INSERT INTO "casnumber" VALUES (546,'557-19-7','C1A');
INSERT INTO "casnumber" VALUES (547,'5571-36-8','R1B');
INSERT INTO "casnumber" VALUES (548,'56-23-5','C2');
INSERT INTO "casnumber" VALUES (549,'56-55-3','C1B');
INSERT INTO "casnumber" VALUES (550,'56073-07-5','R1B');
INSERT INTO "casnumber" VALUES (551,'56073-10-0','R1A');
INSERT INTO "casnumber" VALUES (552,'5625-90-1','C1B M2');
INSERT INTO "casnumber" VALUES (553,'56634-95-8','R2');
INSERT INTO "casnumber" VALUES (554,'569-61-9','C1B');
INSERT INTO "casnumber" VALUES (555,'569-64-2','R2');
INSERT INTO "casnumber" VALUES (556,'57-14-7','C1B');
INSERT INTO "casnumber" VALUES (557,'57-57-8','C1B');
INSERT INTO "casnumber" VALUES (558,'57-74-9','C2');
INSERT INTO "casnumber" VALUES (559,'57044-25-4','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (560,'573-58-0','C1B R2');
INSERT INTO "casnumber" VALUES (561,'57583-34-3','R2');
INSERT INTO "casnumber" VALUES (562,'57583-35-4','R2');
INSERT INTO "casnumber" VALUES (563,'57966-95-7','R2');
INSERT INTO "casnumber" VALUES (564,'58-89-9','LACT');
INSERT INTO "casnumber" VALUES (565,'581-89-5','C1B');
INSERT INTO "casnumber" VALUES (566,'5836-29-3','R1B');
INSERT INTO "casnumber" VALUES (567,'584-84-9','C2');
INSERT INTO "casnumber" VALUES (568,'58591-45-0','C1A');
INSERT INTO "casnumber" VALUES (569,'5873-54-1','C2');
INSERT INTO "casnumber" VALUES (570,'59-88-1','C1B M2');
INSERT INTO "casnumber" VALUES (571,'591-78-6','R2');
INSERT INTO "casnumber" VALUES (572,'592-62-1','C1B R1B');
INSERT INTO "casnumber" VALUES (573,'593-60-2','C1B');
INSERT INTO "casnumber" VALUES (574,'59653-74-6','M1B');
INSERT INTO "casnumber" VALUES (575,'60-09-3','C1B');
INSERT INTO "casnumber" VALUES (576,'60-34-4','C1B');
INSERT INTO "casnumber" VALUES (577,'60-35-5','C2');
INSERT INTO "casnumber" VALUES (578,'60-57-1','C2');
INSERT INTO "casnumber" VALUES (579,'60168-88-9','R2 LACT');
INSERT INTO "casnumber" VALUES (580,'602-01-7','C1B M2 R2');
INSERT INTO "casnumber" VALUES (581,'602-87-9','C1B');
INSERT INTO "casnumber" VALUES (582,'605-50-5','R1B');
INSERT INTO "casnumber" VALUES (583,'60568-05-0','C2');
INSERT INTO "casnumber" VALUES (584,'606-20-2','C1B M2 R2');
INSERT INTO "casnumber" VALUES (585,'6094-40-2','R2');
INSERT INTO "casnumber" VALUES (586,'61-82-5','R2');
INSERT INTO "casnumber" VALUES (587,'610-39-9','C1B M2 R2');
INSERT INTO "casnumber" VALUES (588,'612-52-2','C1A');
INSERT INTO "casnumber" VALUES (589,'612-82-8','C1B');
INSERT INTO "casnumber" VALUES (590,'613-35-4','C1B M2');
INSERT INTO "casnumber" VALUES (591,'615-05-4','C1B M2');
INSERT INTO "casnumber" VALUES (592,'615-28-1','C2 M2');
INSERT INTO "casnumber" VALUES (593,'61571-06-0','R1B');
INSERT INTO "casnumber" VALUES (594,'6164-98-3','C2');
INSERT INTO "casnumber" VALUES (595,'61789-28-4','C1B');
INSERT INTO "casnumber" VALUES (596,'61789-60-4','C1B');
INSERT INTO "casnumber" VALUES (597,'618-85-9','C1B M2 R2');
INSERT INTO "casnumber" VALUES (598,'619-15-8','C1B M2 R2');
INSERT INTO "casnumber" VALUES (599,'62-53-3','C2 M2');
INSERT INTO "casnumber" VALUES (600,'62-55-5','C1B');
INSERT INTO "casnumber" VALUES (601,'62-56-6','C2 R2');
INSERT INTO "casnumber" VALUES (602,'62-75-9','C1B');
INSERT INTO "casnumber" VALUES (603,'621-64-7','C1B');
INSERT INTO "casnumber" VALUES (604,'624-83-9','R2');
INSERT INTO "casnumber" VALUES (605,'625-45-6','R1B');
INSERT INTO "casnumber" VALUES (606,'629-14-1','R1A');
INSERT INTO "casnumber" VALUES (607,'63-25-2','C2');
INSERT INTO "casnumber" VALUES (608,'630-08-0','R1A');
INSERT INTO "casnumber" VALUES (609,'63681-54-9','M2');
INSERT INTO "casnumber" VALUES (610,'64-67-5','C1B M1B');
INSERT INTO "casnumber" VALUES (611,'64-86-8','M1B');
INSERT INTO "casnumber" VALUES (612,'64485-90-1','C2');
INSERT INTO "casnumber" VALUES (613,'64741-41-9','C1B M1B');
INSERT INTO "casnumber" VALUES (614,'64741-42-0','C1B M1B');
INSERT INTO "casnumber" VALUES (615,'64741-45-3','C1B');
INSERT INTO "casnumber" VALUES (616,'64741-46-4','C1B M1B');
INSERT INTO "casnumber" VALUES (617,'64741-47-5','C1B M1B');
INSERT INTO "casnumber" VALUES (618,'64741-48-6','C1B M1B');
INSERT INTO "casnumber" VALUES (619,'64741-50-0','C1A');
INSERT INTO "casnumber" VALUES (620,'64741-51-1','C1A');
INSERT INTO "casnumber" VALUES (621,'64741-52-2','C1A');
INSERT INTO "casnumber" VALUES (622,'64741-53-3','C1A');
INSERT INTO "casnumber" VALUES (623,'64741-54-4','C1B M1B');
INSERT INTO "casnumber" VALUES (624,'64741-55-5','C1B M1B');
INSERT INTO "casnumber" VALUES (625,'64741-57-7','C1B');
INSERT INTO "casnumber" VALUES (626,'64741-59-9','C1B');
INSERT INTO "casnumber" VALUES (627,'64741-60-2','C1B');
INSERT INTO "casnumber" VALUES (628,'64741-61-3','C1B');
INSERT INTO "casnumber" VALUES (629,'64741-62-4','C1B');
INSERT INTO "casnumber" VALUES (630,'64741-63-5','C1B M1B');
INSERT INTO "casnumber" VALUES (631,'64741-64-6','C1B M1B');
INSERT INTO "casnumber" VALUES (632,'64741-65-7','C1B M1B');
INSERT INTO "casnumber" VALUES (633,'64741-66-8','C1B M1B');
INSERT INTO "casnumber" VALUES (634,'64741-67-9','C1B');
INSERT INTO "casnumber" VALUES (635,'64741-68-0','C1B M1B');
INSERT INTO "casnumber" VALUES (636,'64741-69-1','C1B M1B');
INSERT INTO "casnumber" VALUES (637,'64741-70-4','C1B M1B');
INSERT INTO "casnumber" VALUES (638,'64741-74-8','C1B M1B');
INSERT INTO "casnumber" VALUES (639,'64741-75-9','C1B');
INSERT INTO "casnumber" VALUES (640,'64741-76-0','C1B');
INSERT INTO "casnumber" VALUES (641,'64741-77-1','C2');
INSERT INTO "casnumber" VALUES (642,'64741-78-2','C1B M1B');
INSERT INTO "casnumber" VALUES (643,'64741-80-6','C1B');
INSERT INTO "casnumber" VALUES (644,'64741-81-7','C1B');
INSERT INTO "casnumber" VALUES (645,'64741-82-8','C1B');
INSERT INTO "casnumber" VALUES (646,'64741-83-9','C1B M1B');
INSERT INTO "casnumber" VALUES (647,'64741-84-0','C1B M1B');
INSERT INTO "casnumber" VALUES (648,'64741-86-2','C1B');
INSERT INTO "casnumber" VALUES (649,'64741-87-3','C1B M1B');
INSERT INTO "casnumber" VALUES (650,'64741-88-4','C1B');
INSERT INTO "casnumber" VALUES (651,'64741-89-5','C1B');
INSERT INTO "casnumber" VALUES (652,'64741-90-8','C1B');
INSERT INTO "casnumber" VALUES (653,'64741-91-9','C1B');
INSERT INTO "casnumber" VALUES (654,'64741-92-0','C1B M1B');
INSERT INTO "casnumber" VALUES (655,'64741-95-3','C1B');
INSERT INTO "casnumber" VALUES (656,'64741-96-4','C1B');
INSERT INTO "casnumber" VALUES (657,'64741-97-5','C1B');
INSERT INTO "casnumber" VALUES (658,'64742-01-4','C1B');
INSERT INTO "casnumber" VALUES (659,'64742-03-6','C1B');
INSERT INTO "casnumber" VALUES (660,'64742-04-7','C1B');
INSERT INTO "casnumber" VALUES (661,'64742-05-8','C1B');
INSERT INTO "casnumber" VALUES (662,'64742-11-6','C1B');
INSERT INTO "casnumber" VALUES (663,'64742-12-7','C1B');
INSERT INTO "casnumber" VALUES (664,'64742-13-8','C1B');
INSERT INTO "casnumber" VALUES (665,'64742-14-9','C1B');
INSERT INTO "casnumber" VALUES (666,'64742-15-0','C1B M1B');
INSERT INTO "casnumber" VALUES (667,'64742-18-3','C1A');
INSERT INTO "casnumber" VALUES (668,'64742-19-4','C1A');
INSERT INTO "casnumber" VALUES (669,'64742-20-7','C1A');
INSERT INTO "casnumber" VALUES (670,'64742-21-8','C1A');
INSERT INTO "casnumber" VALUES (671,'64742-22-9','C1B M1B');
INSERT INTO "casnumber" VALUES (672,'64742-23-0','C1B M1B');
INSERT INTO "casnumber" VALUES (673,'64742-27-4','C1A');
INSERT INTO "casnumber" VALUES (674,'64742-28-5','C1A');
INSERT INTO "casnumber" VALUES (675,'64742-29-6','C1B');
INSERT INTO "casnumber" VALUES (676,'64742-30-9','C1B');
INSERT INTO "casnumber" VALUES (677,'64742-34-3','C1A');
INSERT INTO "casnumber" VALUES (678,'64742-35-4','C1A');
INSERT INTO "casnumber" VALUES (679,'64742-36-5','C1B');
INSERT INTO "casnumber" VALUES (680,'64742-37-6','C1B');
INSERT INTO "casnumber" VALUES (681,'64742-38-7','C1B');
INSERT INTO "casnumber" VALUES (682,'64742-41-2','C1B');
INSERT INTO "casnumber" VALUES (683,'64742-44-5','C1B');
INSERT INTO "casnumber" VALUES (684,'64742-45-6','C1B');
INSERT INTO "casnumber" VALUES (685,'64742-46-7','C1B');
INSERT INTO "casnumber" VALUES (686,'64742-48-9','C1B M1B');
INSERT INTO "casnumber" VALUES (687,'64742-49-0','C1B M1B');
INSERT INTO "casnumber" VALUES (688,'64742-52-5','C1B');
INSERT INTO "casnumber" VALUES (689,'64742-53-6','C1B');
INSERT INTO "casnumber" VALUES (690,'64742-54-7','C1B');
INSERT INTO "casnumber" VALUES (691,'64742-55-8','C1B');
INSERT INTO "casnumber" VALUES (692,'64742-56-9','C1B');
INSERT INTO "casnumber" VALUES (693,'64742-57-0','C1B');
INSERT INTO "casnumber" VALUES (694,'64742-59-2','C1B');
INSERT INTO "casnumber" VALUES (695,'64742-61-6','C1B');
INSERT INTO "casnumber" VALUES (696,'64742-62-7','C1B');
INSERT INTO "casnumber" VALUES (697,'64742-63-8','C1B');
INSERT INTO "casnumber" VALUES (698,'64742-64-9','C1B');
INSERT INTO "casnumber" VALUES (699,'64742-65-0','C1B');
INSERT INTO "casnumber" VALUES (700,'64742-66-1','C1B M1B');
INSERT INTO "casnumber" VALUES (701,'64742-67-2','C1B');
INSERT INTO "casnumber" VALUES (702,'64742-68-3','C1B');
INSERT INTO "casnumber" VALUES (703,'64742-69-4','C1B');
INSERT INTO "casnumber" VALUES (704,'64742-70-7','C1B');
INSERT INTO "casnumber" VALUES (705,'64742-71-8','C1B');
INSERT INTO "casnumber" VALUES (706,'64742-73-0','C1B M1B');
INSERT INTO "casnumber" VALUES (707,'64742-75-2','C1B');
INSERT INTO "casnumber" VALUES (708,'64742-76-3','C1B');
INSERT INTO "casnumber" VALUES (709,'64742-78-5','C1B');
INSERT INTO "casnumber" VALUES (710,'64742-79-6','C1B');
INSERT INTO "casnumber" VALUES (711,'64742-80-9','C1B');
INSERT INTO "casnumber" VALUES (712,'64742-82-1','C1B M1B');
INSERT INTO "casnumber" VALUES (713,'64742-83-2','C1B M1B');
INSERT INTO "casnumber" VALUES (714,'64742-86-5','C1B');
INSERT INTO "casnumber" VALUES (715,'64742-89-8','C1B M1B');
INSERT INTO "casnumber" VALUES (716,'64742-90-1','C1B');
INSERT INTO "casnumber" VALUES (717,'64742-95-6','C1B M1B');
INSERT INTO "casnumber" VALUES (718,'64743-01-7','C1B');
INSERT INTO "casnumber" VALUES (719,'64969-36-4','C1B');
INSERT INTO "casnumber" VALUES (720,'65195-55-3','R2');
INSERT INTO "casnumber" VALUES (721,'65229-23-4','C1A');
INSERT INTO "casnumber" VALUES (722,'65277-42-1','R1B');
INSERT INTO "casnumber" VALUES (723,'65321-67-7','C1B');
INSERT INTO "casnumber" VALUES (724,'65322-65-8','C2 M2');
INSERT INTO "casnumber" VALUES (725,'65405-96-1','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (726,'65756-41-4','M2');
INSERT INTO "casnumber" VALUES (727,'65996-78-3','C1B M1B');
INSERT INTO "casnumber" VALUES (728,'65996-79-4','C1B M1B');
INSERT INTO "casnumber" VALUES (729,'65996-82-9','C1B M1B');
INSERT INTO "casnumber" VALUES (730,'65996-83-0','C1B M1B');
INSERT INTO "casnumber" VALUES (731,'65996-84-1','C1B M1B');
INSERT INTO "casnumber" VALUES (732,'65996-85-2','C1B M1B');
INSERT INTO "casnumber" VALUES (733,'65996-86-3','C1B M1B');
INSERT INTO "casnumber" VALUES (734,'65996-87-4','C1B M1B');
INSERT INTO "casnumber" VALUES (735,'65996-88-5','C1B M1B');
INSERT INTO "casnumber" VALUES (736,'65996-89-6','C1A');
INSERT INTO "casnumber" VALUES (737,'65996-90-9','C1A');
INSERT INTO "casnumber" VALUES (738,'65996-91-0','C1B');
INSERT INTO "casnumber" VALUES (739,'65996-92-1','C1B');
INSERT INTO "casnumber" VALUES (740,'65996-93-2','C1A M1B R1B');
INSERT INTO "casnumber" VALUES (741,'66-81-9','M2 R1B');
INSERT INTO "casnumber" VALUES (742,'66246-88-6','R2');
INSERT INTO "casnumber" VALUES (743,'66938-41-8','M2');
INSERT INTO "casnumber" VALUES (744,'67-66-3','C2 R2');
INSERT INTO "casnumber" VALUES (745,'67129-08-2','C2');
INSERT INTO "casnumber" VALUES (746,'67564-91-4','R2');
INSERT INTO "casnumber" VALUES (747,'67891-79-6','C1B M1B');
INSERT INTO "casnumber" VALUES (748,'67891-80-9','C1B M1B');
INSERT INTO "casnumber" VALUES (749,'67952-43-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (750,'68-12-2','R1B');
INSERT INTO "casnumber" VALUES (751,'680-31-9','C1B M1B');
INSERT INTO "casnumber" VALUES (752,'68016-03-5','C1A');
INSERT INTO "casnumber" VALUES (753,'6804-07-5','C1B');
INSERT INTO "casnumber" VALUES (754,'68049-83-2','R1B');
INSERT INTO "casnumber" VALUES (755,'6807-17-6','R1B');
INSERT INTO "casnumber" VALUES (756,'68130-19-8','C1A R1A');
INSERT INTO "casnumber" VALUES (757,'68130-36-9','C1A');
INSERT INTO "casnumber" VALUES (758,'68131-49-7','C1B M1B');
INSERT INTO "casnumber" VALUES (759,'68131-75-9','C1A M1B');
INSERT INTO "casnumber" VALUES (760,'68134-59-8','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (761,'68157-60-8','C2');
INSERT INTO "casnumber" VALUES (762,'68186-89-0','C1A');
INSERT INTO "casnumber" VALUES (763,'68187-57-5','C1B');
INSERT INTO "casnumber" VALUES (764,'68188-48-7','C1B');
INSERT INTO "casnumber" VALUES (765,'683-18-1','M2 R1B');
INSERT INTO "casnumber" VALUES (766,'68307-98-2','C1A M1B');
INSERT INTO "casnumber" VALUES (767,'68307-99-3','C1A M1B');
INSERT INTO "casnumber" VALUES (768,'68308-00-9','C1A M1B');
INSERT INTO "casnumber" VALUES (769,'68308-01-0','C1A M1B');
INSERT INTO "casnumber" VALUES (770,'68308-03-2','C1B M1B');
INSERT INTO "casnumber" VALUES (771,'68308-04-3','C1A M1B');
INSERT INTO "casnumber" VALUES (772,'68308-05-4','C1A M1B');
INSERT INTO "casnumber" VALUES (773,'68308-06-5','C1A M1B');
INSERT INTO "casnumber" VALUES (774,'68308-07-6','C1A M1B');
INSERT INTO "casnumber" VALUES (775,'68308-08-7','C1A M1B');
INSERT INTO "casnumber" VALUES (776,'68308-09-8','C1A M1B');
INSERT INTO "casnumber" VALUES (777,'68308-10-1','C1A M1B');
INSERT INTO "casnumber" VALUES (778,'68308-11-2','C1A M1B');
INSERT INTO "casnumber" VALUES (779,'68308-12-3','C1B M1B');
INSERT INTO "casnumber" VALUES (780,'68333-22-2','C1B');
INSERT INTO "casnumber" VALUES (781,'68333-25-5','C1B');
INSERT INTO "casnumber" VALUES (782,'68333-26-6','C1B');
INSERT INTO "casnumber" VALUES (783,'68333-27-7','C1B');
INSERT INTO "casnumber" VALUES (784,'68333-28-8','C1B');
INSERT INTO "casnumber" VALUES (785,'68334-30-5','C2');
INSERT INTO "casnumber" VALUES (786,'68391-11-7','C1B M1B');
INSERT INTO "casnumber" VALUES (787,'68409-99-4','C1A M1B');
INSERT INTO "casnumber" VALUES (788,'68410-05-9','C1B M1B');
INSERT INTO "casnumber" VALUES (789,'68410-71-9','C1B M1B');
INSERT INTO "casnumber" VALUES (790,'68410-96-8','C1B M1B');
INSERT INTO "casnumber" VALUES (791,'68410-97-9','C1B M1B');
INSERT INTO "casnumber" VALUES (792,'68410-98-0','C1B M1B');
INSERT INTO "casnumber" VALUES (793,'68425-29-6','C1B M1B');
INSERT INTO "casnumber" VALUES (794,'68425-35-4','C1B M1B');
INSERT INTO "casnumber" VALUES (795,'68475-57-0','C1A M1B');
INSERT INTO "casnumber" VALUES (796,'68475-58-1','C1A M1B');
INSERT INTO "casnumber" VALUES (797,'68475-59-2','C1A M1B');
INSERT INTO "casnumber" VALUES (798,'68475-60-5','C1A M1B');
INSERT INTO "casnumber" VALUES (799,'68475-70-7','C1B M1B');
INSERT INTO "casnumber" VALUES (800,'68475-79-6','C1B M1B');
INSERT INTO "casnumber" VALUES (801,'68475-80-9','C1B');
INSERT INTO "casnumber" VALUES (802,'68476-26-6','C1A M1B');
INSERT INTO "casnumber" VALUES (803,'68476-29-9','C1A M1B');
INSERT INTO "casnumber" VALUES (804,'68476-30-2','C2');
INSERT INTO "casnumber" VALUES (805,'68476-31-3','C2');
INSERT INTO "casnumber" VALUES (806,'68476-32-4','C1B');
INSERT INTO "casnumber" VALUES (807,'68476-33-5','C1B');
INSERT INTO "casnumber" VALUES (808,'68476-34-6','C2');
INSERT INTO "casnumber" VALUES (809,'68476-40-4','C1A M1B');
INSERT INTO "casnumber" VALUES (810,'68476-42-6','C1A M1B');
INSERT INTO "casnumber" VALUES (811,'68476-46-0','C1B M1B');
INSERT INTO "casnumber" VALUES (812,'68476-47-1','C1B M1B');
INSERT INTO "casnumber" VALUES (813,'68476-49-3','C1A M1B');
INSERT INTO "casnumber" VALUES (814,'68476-50-6','C1B M1B');
INSERT INTO "casnumber" VALUES (815,'68476-55-1','C1B M1B');
INSERT INTO "casnumber" VALUES (816,'68476-85-7','C1A M1B');
INSERT INTO "casnumber" VALUES (817,'68476-86-8','C1A M1B');
INSERT INTO "casnumber" VALUES (818,'68477-23-6','C1B M1B');
INSERT INTO "casnumber" VALUES (819,'68477-29-2','C1B');
INSERT INTO "casnumber" VALUES (820,'68477-30-5','C1B');
INSERT INTO "casnumber" VALUES (821,'68477-31-6','C1B');
INSERT INTO "casnumber" VALUES (822,'68477-33-8','C1A M1B');
INSERT INTO "casnumber" VALUES (823,'68477-34-9','C1B M1B');
INSERT INTO "casnumber" VALUES (824,'68477-35-0','C1A M1B');
INSERT INTO "casnumber" VALUES (825,'68477-38-3','C1B');
INSERT INTO "casnumber" VALUES (826,'68477-50-9','C1B M1B');
INSERT INTO "casnumber" VALUES (827,'68477-53-2','C1B M1B');
INSERT INTO "casnumber" VALUES (828,'68477-55-4','C1B M1B');
INSERT INTO "casnumber" VALUES (829,'68477-61-2','C1B M1B');
INSERT INTO "casnumber" VALUES (830,'68477-65-6','C1A M1B');
INSERT INTO "casnumber" VALUES (831,'68477-66-7','C1A M1B');
INSERT INTO "casnumber" VALUES (832,'68477-67-8','C1A M1B');
INSERT INTO "casnumber" VALUES (833,'68477-68-9','C1A M1B');
INSERT INTO "casnumber" VALUES (834,'68477-69-0','C1A M1B');
INSERT INTO "casnumber" VALUES (835,'68477-70-3','C1A M1B');
INSERT INTO "casnumber" VALUES (836,'68477-71-4','C1A M1B');
INSERT INTO "casnumber" VALUES (837,'68477-72-5','C1A M1B');
INSERT INTO "casnumber" VALUES (838,'68477-73-6','C1A M1B');
INSERT INTO "casnumber" VALUES (839,'68477-74-7','C1A M1B');
INSERT INTO "casnumber" VALUES (840,'68477-75-8','C1A M1B');
INSERT INTO "casnumber" VALUES (841,'68477-76-9','C1A M1B');
INSERT INTO "casnumber" VALUES (842,'68477-77-0','C1A M1B');
INSERT INTO "casnumber" VALUES (843,'68477-79-2','C1A M1B');
INSERT INTO "casnumber" VALUES (844,'68477-80-5','C1A M1B');
INSERT INTO "casnumber" VALUES (845,'68477-81-6','C1A M1B');
INSERT INTO "casnumber" VALUES (846,'68477-82-7','C1A M1B');
INSERT INTO "casnumber" VALUES (847,'68477-83-8','C1A M1B');
INSERT INTO "casnumber" VALUES (848,'68477-84-9','C1A M1B');
INSERT INTO "casnumber" VALUES (849,'68477-85-0','C1A M1B');
INSERT INTO "casnumber" VALUES (850,'68477-86-1','C1A M1B');
INSERT INTO "casnumber" VALUES (851,'68477-87-2','C1A M1B');
INSERT INTO "casnumber" VALUES (852,'68477-89-4','C1B M1B');
INSERT INTO "casnumber" VALUES (853,'68477-90-7','C1A M1B');
INSERT INTO "casnumber" VALUES (854,'68477-91-8','C1A M1B');
INSERT INTO "casnumber" VALUES (855,'68477-92-9','C1A M1B');
INSERT INTO "casnumber" VALUES (856,'68477-93-0','C1A M1B');
INSERT INTO "casnumber" VALUES (857,'68477-94-1','C1A M1B');
INSERT INTO "casnumber" VALUES (858,'68477-95-2','C1A M1B');
INSERT INTO "casnumber" VALUES (859,'68477-96-3','C1A M1B');
INSERT INTO "casnumber" VALUES (860,'68477-97-4','C1A M1B');
INSERT INTO "casnumber" VALUES (861,'68477-98-5','C1A M1B');
INSERT INTO "casnumber" VALUES (862,'68477-99-6','C1A M1B');
INSERT INTO "casnumber" VALUES (863,'68478-00-2','C1A M1B');
INSERT INTO "casnumber" VALUES (864,'68478-01-3','C1A M1B');
INSERT INTO "casnumber" VALUES (865,'68478-02-4','C1A M1B');
INSERT INTO "casnumber" VALUES (866,'68478-03-5','C1A M1B');
INSERT INTO "casnumber" VALUES (867,'68478-04-6','C1A M1B');
INSERT INTO "casnumber" VALUES (868,'68478-05-7','C1A M1B');
INSERT INTO "casnumber" VALUES (869,'68478-12-6','C1B M1B');
INSERT INTO "casnumber" VALUES (870,'68478-13-7','C1B');
INSERT INTO "casnumber" VALUES (871,'68478-15-9','C1B M1B');
INSERT INTO "casnumber" VALUES (872,'68478-16-0','C1B M1B');
INSERT INTO "casnumber" VALUES (873,'68478-17-1','C1B');
INSERT INTO "casnumber" VALUES (874,'68478-21-7','C1A M1B');
INSERT INTO "casnumber" VALUES (875,'68478-22-8','C1A M1B');
INSERT INTO "casnumber" VALUES (876,'68478-24-0','C1A M1B');
INSERT INTO "casnumber" VALUES (877,'68478-25-1','C1A M1B');
INSERT INTO "casnumber" VALUES (878,'68478-26-2','C1A M1B');
INSERT INTO "casnumber" VALUES (879,'68478-27-3','C1A M1B');
INSERT INTO "casnumber" VALUES (880,'68478-28-4','C1A M1B');
INSERT INTO "casnumber" VALUES (881,'68478-29-5','C1A M1B');
INSERT INTO "casnumber" VALUES (882,'68478-30-8','C1A M1B');
INSERT INTO "casnumber" VALUES (883,'68478-32-0','C1A M1B');
INSERT INTO "casnumber" VALUES (884,'68478-33-1','C1A M1B');
INSERT INTO "casnumber" VALUES (885,'68478-34-2','C1A M1B');
INSERT INTO "casnumber" VALUES (886,'68512-61-8','C1B');
INSERT INTO "casnumber" VALUES (887,'68512-62-9','C1B');
INSERT INTO "casnumber" VALUES (888,'68512-78-7','C1B M1B');
INSERT INTO "casnumber" VALUES (889,'68512-91-4','C1A M1B');
INSERT INTO "casnumber" VALUES (890,'68513-02-0','C1B M1B');
INSERT INTO "casnumber" VALUES (891,'68513-03-1','C1B M1B');
INSERT INTO "casnumber" VALUES (892,'68513-14-4','C1A M1B');
INSERT INTO "casnumber" VALUES (893,'68513-15-5','C1A M1B');
INSERT INTO "casnumber" VALUES (894,'68513-16-6','C1A M1B');
INSERT INTO "casnumber" VALUES (895,'68513-17-7','C1A M1B');
INSERT INTO "casnumber" VALUES (896,'68513-18-8','C1A M1B');
INSERT INTO "casnumber" VALUES (897,'68513-19-9','C1A M1B');
INSERT INTO "casnumber" VALUES (898,'68513-63-3','C1B M1B');
INSERT INTO "casnumber" VALUES (899,'68513-66-6','C1A M1B');
INSERT INTO "casnumber" VALUES (900,'68513-69-9','C1B');
INSERT INTO "casnumber" VALUES (901,'68513-87-1','C1B M1B');
INSERT INTO "casnumber" VALUES (902,'68514-15-8','C1B M1B');
INSERT INTO "casnumber" VALUES (903,'68514-31-8','C1A M1B');
INSERT INTO "casnumber" VALUES (904,'68514-36-3','C1A M1B');
INSERT INTO "casnumber" VALUES (905,'68514-79-4','C1B M1B');
INSERT INTO "casnumber" VALUES (906,'68515-42-4','R1B');
INSERT INTO "casnumber" VALUES (907,'68515-50-4','R1B');
INSERT INTO "casnumber" VALUES (908,'68515-84-4','C1A');
INSERT INTO "casnumber" VALUES (909,'68516-20-1','C1B M1B');
INSERT INTO "casnumber" VALUES (910,'68527-15-1','C1A M1B');
INSERT INTO "casnumber" VALUES (911,'68527-16-2','C1A M1B');
INSERT INTO "casnumber" VALUES (912,'68527-18-4','C1B');
INSERT INTO "casnumber" VALUES (913,'68527-19-5','C1A M1B');
INSERT INTO "casnumber" VALUES (914,'68527-21-9','C1B M1B');
INSERT INTO "casnumber" VALUES (915,'68527-22-0','C1B M1B');
INSERT INTO "casnumber" VALUES (916,'68527-23-1','C1B M1B');
INSERT INTO "casnumber" VALUES (917,'68527-26-4','C1B M1B');
INSERT INTO "casnumber" VALUES (918,'68527-27-5','C1B M1B');
INSERT INTO "casnumber" VALUES (919,'68553-00-4','C1B');
INSERT INTO "casnumber" VALUES (920,'68555-24-8','C1B M1B');
INSERT INTO "casnumber" VALUES (921,'68602-82-4','C1A M1B');
INSERT INTO "casnumber" VALUES (922,'68602-83-5','C1A M1B');
INSERT INTO "casnumber" VALUES (923,'68602-84-6','C1A M1B');
INSERT INTO "casnumber" VALUES (924,'68603-00-9','C1B M1B');
INSERT INTO "casnumber" VALUES (925,'68603-01-0','C1B M1B');
INSERT INTO "casnumber" VALUES (926,'68603-03-2','C1B M1B');
INSERT INTO "casnumber" VALUES (927,'68603-08-7','C1B M1B');
INSERT INTO "casnumber" VALUES (928,'68606-10-0','C1B M1B');
INSERT INTO "casnumber" VALUES (929,'68606-11-1','C1B M1B');
INSERT INTO "casnumber" VALUES (930,'68606-25-7','C1A M1B');
INSERT INTO "casnumber" VALUES (931,'68606-26-8','C1A M1B');
INSERT INTO "casnumber" VALUES (932,'68606-27-9','C1A M1B');
INSERT INTO "casnumber" VALUES (933,'68606-34-8','C1A M1B');
INSERT INTO "casnumber" VALUES (934,'68607-11-4','C1A M1B');
INSERT INTO "casnumber" VALUES (935,'68607-30-7','C1B');
INSERT INTO "casnumber" VALUES (936,'68610-24-2','C1A');
INSERT INTO "casnumber" VALUES (937,'68694-11-1','R1B');
INSERT INTO "casnumber" VALUES (938,'68783-00-6','C1B');
INSERT INTO "casnumber" VALUES (939,'68783-04-0','C1B');
INSERT INTO "casnumber" VALUES (940,'68783-06-2','C1A M1B');
INSERT INTO "casnumber" VALUES (941,'68783-07-3','C1A M1B');
INSERT INTO "casnumber" VALUES (942,'68783-08-4','C1B');
INSERT INTO "casnumber" VALUES (943,'68783-09-5','C1B M1B');
INSERT INTO "casnumber" VALUES (944,'68783-12-0','C1B M1B');
INSERT INTO "casnumber" VALUES (945,'68783-13-1','C1B');
INSERT INTO "casnumber" VALUES (946,'68783-64-2','C1A M1B');
INSERT INTO "casnumber" VALUES (947,'68783-65-3','C1A M1B');
INSERT INTO "casnumber" VALUES (948,'68783-66-4','C1B M1B');
INSERT INTO "casnumber" VALUES (949,'68814-67-5','C1A M1B');
INSERT INTO "casnumber" VALUES (950,'68814-89-1','C1B');
INSERT INTO "casnumber" VALUES (951,'68814-90-4','C1A M1B');
INSERT INTO "casnumber" VALUES (952,'68815-21-4','C1B M1B');
INSERT INTO "casnumber" VALUES (953,'68911-58-0','C1A M1B');
INSERT INTO "casnumber" VALUES (954,'68911-59-1','C1A M1B');
INSERT INTO "casnumber" VALUES (955,'68918-99-0','C1A M1B');
INSERT INTO "casnumber" VALUES (956,'68919-00-6','C1A M1B');
INSERT INTO "casnumber" VALUES (957,'68919-01-7','C1A M1B');
INSERT INTO "casnumber" VALUES (958,'68919-02-8','C1A M1B');
INSERT INTO "casnumber" VALUES (959,'68919-03-9','C1A M1B');
INSERT INTO "casnumber" VALUES (960,'68919-04-0','C1A M1B');
INSERT INTO "casnumber" VALUES (961,'68919-05-1','C1A M1B');
INSERT INTO "casnumber" VALUES (962,'68919-06-2','C1A M1B');
INSERT INTO "casnumber" VALUES (963,'68919-07-3','C1A M1B');
INSERT INTO "casnumber" VALUES (964,'68919-08-4','C1a M1B');
INSERT INTO "casnumber" VALUES (965,'68919-09-5','C1A M1B');
INSERT INTO "casnumber" VALUES (966,'68919-10-8','C1A M1B');
INSERT INTO "casnumber" VALUES (967,'68919-11-9','C1A M1B');
INSERT INTO "casnumber" VALUES (968,'68919-12-0','C1A M1B');
INSERT INTO "casnumber" VALUES (969,'68919-20-0','C1A M1B');
INSERT INTO "casnumber" VALUES (970,'68919-37-9','C1B M1B');
INSERT INTO "casnumber" VALUES (971,'68919-39-1','C1B M1B');
INSERT INTO "casnumber" VALUES (972,'68921-08-4','C1B M1B');
INSERT INTO "casnumber" VALUES (973,'68921-09-5','C1B M1B');
INSERT INTO "casnumber" VALUES (974,'68937-63-3','C1B M1B');
INSERT INTO "casnumber" VALUES (975,'68952-76-1','C1A M1B');
INSERT INTO "casnumber" VALUES (976,'68952-77-2','C1A M1B');
INSERT INTO "casnumber" VALUES (977,'68952-79-4','C1A M1B');
INSERT INTO "casnumber" VALUES (978,'68952-80-7','C1A M1B');
INSERT INTO "casnumber" VALUES (979,'68952-81-8','C1A M1B');
INSERT INTO "casnumber" VALUES (980,'68952-82-9','C1A M1B');
INSERT INTO "casnumber" VALUES (981,'68955-27-1','C1B');
INSERT INTO "casnumber" VALUES (982,'68955-28-2','C1A M1B');
INSERT INTO "casnumber" VALUES (983,'68955-29-3','C1B M1B');
INSERT INTO "casnumber" VALUES (984,'68955-33-9','C1A M1B');
INSERT INTO "casnumber" VALUES (985,'68955-34-0','C1A M1B');
INSERT INTO "casnumber" VALUES (986,'68955-35-1','C1B M1B');
INSERT INTO "casnumber" VALUES (987,'68955-36-2','C1B');
INSERT INTO "casnumber" VALUES (988,'68989-88-8','C1A M1B');
INSERT INTO "casnumber" VALUES (989,'68990-61-4','C1B');
INSERT INTO "casnumber" VALUES (990,'69012-50-6','C1A');
INSERT INTO "casnumber" VALUES (991,'69094-18-4','C2');
INSERT INTO "casnumber" VALUES (992,'69227-51-6','M2');
INSERT INTO "casnumber" VALUES (993,'6923-22-4','M2');
INSERT INTO "casnumber" VALUES (994,'69806-50-4','R1B');
INSERT INTO "casnumber" VALUES (995,'70-25-7','C1B');
INSERT INTO "casnumber" VALUES (996,'70225-14-8','C2 R1B LACT');
INSERT INTO "casnumber" VALUES (997,'70321-67-4','C1B M1B');
INSERT INTO "casnumber" VALUES (998,'70321-79-8','C1B');
INSERT INTO "casnumber" VALUES (999,'70321-80-1','C1B');
INSERT INTO "casnumber" VALUES (1000,'70592-76-6','C1B');
INSERT INTO "casnumber" VALUES (1001,'70592-77-7','C1B');
INSERT INTO "casnumber" VALUES (1002,'70592-78-8','C1B');
INSERT INTO "casnumber" VALUES (1003,'70657-70-4','R1B');
INSERT INTO "casnumber" VALUES (1004,'70692-93-2','C1A');
INSERT INTO "casnumber" VALUES (1005,'70987-78-9','C1B M2');
INSERT INTO "casnumber" VALUES (1006,'71-43-2','C1A M1B');
INSERT INTO "casnumber" VALUES (1007,'71-48-7','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (1008,'71720-48-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1009,'71751-41-2','R2');
INSERT INTO "casnumber" VALUES (1010,'71868-10-5','R1B');
INSERT INTO "casnumber" VALUES (1011,'71888-89-6','R1B');
INSERT INTO "casnumber" VALUES (1012,'71957-07-8','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1013,'7226-23-5','R2');
INSERT INTO "casnumber" VALUES (1014,'72319-19-8','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1015,'72490-01-8','C2');
INSERT INTO "casnumber" VALUES (1016,'72623-85-9','C1B');
INSERT INTO "casnumber" VALUES (1017,'72623-86-0','C1B');
INSERT INTO "casnumber" VALUES (1018,'72623-87-1','C1B');
INSERT INTO "casnumber" VALUES (1019,'73665-18-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1020,'74-83-9','M2');
INSERT INTO "casnumber" VALUES (1021,'74-87-3','C2');
INSERT INTO "casnumber" VALUES (1022,'74-88-4','C2');
INSERT INTO "casnumber" VALUES (1023,'74-96-4','C2');
INSERT INTO "casnumber" VALUES (1024,'74070-46-5','C2');
INSERT INTO "casnumber" VALUES (1025,'74195-78-1','C1A');
INSERT INTO "casnumber" VALUES (1026,'7425-14-1','R2');
INSERT INTO "casnumber" VALUES (1027,'7439-92-1','R1A LACT');
INSERT INTO "casnumber" VALUES (1028,'7439-97-6','R1B');
INSERT INTO "casnumber" VALUES (1029,'7440-02-0','C2');
INSERT INTO "casnumber" VALUES (1030,'7440-41-7','C1B');
INSERT INTO "casnumber" VALUES (1031,'7440-43-9','C1B M2 R2');
INSERT INTO "casnumber" VALUES (1032,'7446-27-7','R1A');
INSERT INTO "casnumber" VALUES (1033,'74499-35-7','R1B');
INSERT INTO "casnumber" VALUES (1034,'74646-29-0','C1A');
INSERT INTO "casnumber" VALUES (1035,'74753-18-7','C1B');
INSERT INTO "casnumber" VALUES (1036,'74869-21-9','C1B');
INSERT INTO "casnumber" VALUES (1037,'74869-22-0','C1B');
INSERT INTO "casnumber" VALUES (1038,'7487-94-7','M2 R2');
INSERT INTO "casnumber" VALUES (1039,'75-00-3','C2');
INSERT INTO "casnumber" VALUES (1040,'75-01-4','C1A');
INSERT INTO "casnumber" VALUES (1041,'75-07-0','C2');
INSERT INTO "casnumber" VALUES (1042,'75-09-2','C2');
INSERT INTO "casnumber" VALUES (1043,'75-12-7','R1B');
INSERT INTO "casnumber" VALUES (1044,'75-15-0','R2');
INSERT INTO "casnumber" VALUES (1045,'75-21-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1046,'75-26-3','R1A');
INSERT INTO "casnumber" VALUES (1047,'75-28-5','C1A M1B');
INSERT INTO "casnumber" VALUES (1048,'75-35-4','C2');
INSERT INTO "casnumber" VALUES (1049,'75-55-8','C1B');
INSERT INTO "casnumber" VALUES (1050,'75-56-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1051,'75-91-2','M2');
INSERT INTO "casnumber" VALUES (1052,'75113-37-0','M2 R1B');
INSERT INTO "casnumber" VALUES (1053,'753-73-1','R2');
INSERT INTO "casnumber" VALUES (1054,'75660-25-2','M2');
INSERT INTO "casnumber" VALUES (1055,'7572-29-4','C2');
INSERT INTO "casnumber" VALUES (1056,'7580-31-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1057,'75980-60-8','R2');
INSERT INTO "casnumber" VALUES (1058,'76-01-7','C2');
INSERT INTO "casnumber" VALUES (1059,'76-44-8','C2');
INSERT INTO "casnumber" VALUES (1060,'76-87-9','C2 R2');
INSERT INTO "casnumber" VALUES (1061,'7632-04-4','R1B');
INSERT INTO "casnumber" VALUES (1062,'764-41-0','C1B');
INSERT INTO "casnumber" VALUES (1063,'7646-79-9','C1B M2 R1B');
INSERT INTO "casnumber" VALUES (1064,'77-09-8','C1B M2 R2');
INSERT INTO "casnumber" VALUES (1065,'77-58-7','M2 R1B');
INSERT INTO "casnumber" VALUES (1066,'77-78-1','C1B M2');
INSERT INTO "casnumber" VALUES (1067,'7718-54-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1068,'77182-82-2','R1B');
INSERT INTO "casnumber" VALUES (1069,'77402-03-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1070,'77402-05-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1071,'77536-66-4','C1A');
INSERT INTO "casnumber" VALUES (1072,'77536-67-5','C1A');
INSERT INTO "casnumber" VALUES (1073,'77536-68-6','C1A');
INSERT INTO "casnumber" VALUES (1074,'7757-95-1','C1A');
INSERT INTO "casnumber" VALUES (1075,'7758-01-2','C1B');
INSERT INTO "casnumber" VALUES (1076,'7758-97-6','C1B R1A');
INSERT INTO "casnumber" VALUES (1077,'7775-11-3','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (1078,'7778-50-9','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (1079,'7778-73-6','C2');
INSERT INTO "casnumber" VALUES (1080,'777891-21-1','R2');
INSERT INTO "casnumber" VALUES (1081,'7784-40-9','C1A R1A');
INSERT INTO "casnumber" VALUES (1082,'7786-81-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1083,'7789-00-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1084,'7789-06-2','C1B');
INSERT INTO "casnumber" VALUES (1085,'7789-09-5','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (1086,'7790-79-6','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (1087,'7790-80-9','C2');
INSERT INTO "casnumber" VALUES (1088,'78-59-1','C2');
INSERT INTO "casnumber" VALUES (1089,'78-79-5','C1B M2');
INSERT INTO "casnumber" VALUES (1090,'78-87-5','C1B');
INSERT INTO "casnumber" VALUES (1091,'78-88-6','M2');
INSERT INTO "casnumber" VALUES (1092,'7803-49-8','C2');
INSERT INTO "casnumber" VALUES (1093,'79-00-5','C2');
INSERT INTO "casnumber" VALUES (1094,'79-01-6','C1B M2');
INSERT INTO "casnumber" VALUES (1095,'79-06-1','C1B M1B R2');
INSERT INTO "casnumber" VALUES (1096,'79-07-2','R2');
INSERT INTO "casnumber" VALUES (1097,'79-16-3','R1B');
INSERT INTO "casnumber" VALUES (1098,'79-44-7','C1B');
INSERT INTO "casnumber" VALUES (1099,'79-46-9','C1B');
INSERT INTO "casnumber" VALUES (1100,'79234-33-6','M2');
INSERT INTO "casnumber" VALUES (1101,'79241-46-6','R2');
INSERT INTO "casnumber" VALUES (1102,'79622-59-6','R2');
INSERT INTO "casnumber" VALUES (1103,'79815-20-6','R2');
INSERT INTO "casnumber" VALUES (1104,'80-05-7','R1B');
INSERT INTO "casnumber" VALUES (1105,'8001-35-2','C2');
INSERT INTO "casnumber" VALUES (1106,'8001-58-9','C1B');
INSERT INTO "casnumber" VALUES (1107,'8002-05-9','C1B');
INSERT INTO "casnumber" VALUES (1108,'8006-61-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1109,'8007-45-2','C1A');
INSERT INTO "casnumber" VALUES (1110,'8009-03-8','C1B');
INSERT INTO "casnumber" VALUES (1111,'8018-01-7','R2');
INSERT INTO "casnumber" VALUES (1112,'8030-30-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1113,'8032-32-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1114,'80387-97-9','R1B');
INSERT INTO "casnumber" VALUES (1115,'8052-41-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1116,'80844-07-1','LACT');
INSERT INTO "casnumber" VALUES (1117,'81-14-1','C2');
INSERT INTO "casnumber" VALUES (1118,'81-15-2','C2');
INSERT INTO "casnumber" VALUES (1119,'81-81-2','R1A');
INSERT INTO "casnumber" VALUES (1120,'81880-96-8','M2');
INSERT INTO "casnumber" VALUES (1121,'823-40-5','M2');
INSERT INTO "casnumber" VALUES (1122,'82413-20-5','C2 R1B');
INSERT INTO "casnumber" VALUES (1123,'82560-54-1','R2');
INSERT INTO "casnumber" VALUES (1124,'82657-04-3','C2');
INSERT INTO "casnumber" VALUES (1125,'83056-32-0','M2');
INSERT INTO "casnumber" VALUES (1126,'838-88-0','C1B');
INSERT INTO "casnumber" VALUES (1127,'83968-67-6','M2');
INSERT INTO "casnumber" VALUES (1128,'84-61-7','R1B');
INSERT INTO "casnumber" VALUES (1129,'84-65-1','C1B');
INSERT INTO "casnumber" VALUES (1130,'84-69-5','R1B');
INSERT INTO "casnumber" VALUES (1131,'84-74-2','R1B');
INSERT INTO "casnumber" VALUES (1132,'84-75-3','R1B');
INSERT INTO "casnumber" VALUES (1133,'84196-22-5','M2');
INSERT INTO "casnumber" VALUES (1134,'842-07-9','C2 M2');
INSERT INTO "casnumber" VALUES (1135,'84245-12-5','C1B M1B R1B');
INSERT INTO "casnumber" VALUES (1136,'84332-86-5','C2');
INSERT INTO "casnumber" VALUES (1137,'84650-02-2','C1B');
INSERT INTO "casnumber" VALUES (1138,'84650-03-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1139,'84650-04-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1140,'84776-45-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1141,'84777-06-0','R1B');
INSERT INTO "casnumber" VALUES (1142,'84852-15-3','R2');
INSERT INTO "casnumber" VALUES (1143,'84852-35-7','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1144,'84852-36-8','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1145,'84852-37-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1146,'84852-39-1','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1147,'84988-93-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1148,'84989-03-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1149,'84989-04-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1150,'84989-05-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1151,'84989-06-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1152,'84989-07-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1153,'84989-09-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1154,'84989-10-6','C1B');
INSERT INTO "casnumber" VALUES (1155,'84989-11-7','C1B');
INSERT INTO "casnumber" VALUES (1156,'84989-12-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1157,'85-68-7','R1B');
INSERT INTO "casnumber" VALUES (1158,'85029-51-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1159,'85029-74-9','C1B');
INSERT INTO "casnumber" VALUES (1160,'85116-53-6','C1B');
INSERT INTO "casnumber" VALUES (1161,'85116-58-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1162,'85116-59-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1163,'85116-60-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1164,'85116-61-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1165,'85117-03-9','C1B');
INSERT INTO "casnumber" VALUES (1166,'85135-77-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1167,'85136-74-9','C1B');
INSERT INTO "casnumber" VALUES (1168,'85166-19-4','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1169,'85407-90-5','M2');
INSERT INTO "casnumber" VALUES (1170,'85508-43-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1171,'85508-44-7','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1172,'85508-45-8','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1173,'85508-46-9','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1174,'85509-19-9','C2 R1B');
INSERT INTO "casnumber" VALUES (1175,'85535-84-8','C2');
INSERT INTO "casnumber" VALUES (1176,'85535-85-9','LACT');
INSERT INTO "casnumber" VALUES (1177,'85536-17-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1178,'85536-19-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1179,'85536-20-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1180,'85551-28-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1181,'85954-11-6','C2');
INSERT INTO "casnumber" VALUES (1182,'86-88-4','C2');
INSERT INTO "casnumber" VALUES (1183,'86290-81-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1184,'86552-32-1','C2');
INSERT INTO "casnumber" VALUES (1185,'87-62-7','C2');
INSERT INTO "casnumber" VALUES (1186,'87-66-1','M2');
INSERT INTO "casnumber" VALUES (1187,'87-86-5','C2');
INSERT INTO "casnumber" VALUES (1188,'872-50-4','R1B');
INSERT INTO "casnumber" VALUES (1189,'87691-88-1','R2');
INSERT INTO "casnumber" VALUES (1190,'87741-01-3','C1A M1B');
INSERT INTO "casnumber" VALUES (1191,'87820-88-0','C2');
INSERT INTO "casnumber" VALUES (1192,'88-06-2','C2');
INSERT INTO "casnumber" VALUES (1193,'88-10-8','C2');
INSERT INTO "casnumber" VALUES (1194,'88-12-0','C2');
INSERT INTO "casnumber" VALUES (1195,'88-72-2','C1B M1B R2');
INSERT INTO "casnumber" VALUES (1196,'88-85-7','R1B');
INSERT INTO "casnumber" VALUES (1197,'88671-89-0','R2');
INSERT INTO "casnumber" VALUES (1198,'90-04-0','C1B M2');
INSERT INTO "casnumber" VALUES (1199,'90-41-5','C2');
INSERT INTO "casnumber" VALUES (1200,'90-94-8','C1B M2');
INSERT INTO "casnumber" VALUES (1201,'900-95-8','C2 R2');
INSERT INTO "casnumber" VALUES (1202,'90035-08-8','R1B');
INSERT INTO "casnumber" VALUES (1203,'90622-53-0','C1B');
INSERT INTO "casnumber" VALUES (1204,'90622-55-2','C1A M1B');
INSERT INTO "casnumber" VALUES (1205,'90640-80-5','C1B');
INSERT INTO "casnumber" VALUES (1206,'90640-81-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1207,'90640-82-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1208,'90640-84-9','C1B');
INSERT INTO "casnumber" VALUES (1209,'90640-85-0','C1B');
INSERT INTO "casnumber" VALUES (1210,'90640-86-1','C1B');
INSERT INTO "casnumber" VALUES (1211,'90640-87-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1212,'90640-88-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1213,'90640-89-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1214,'90640-90-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1215,'90640-91-8','C1B');
INSERT INTO "casnumber" VALUES (1216,'90640-92-9','C1B');
INSERT INTO "casnumber" VALUES (1217,'90640-93-0','C1B');
INSERT INTO "casnumber" VALUES (1218,'90640-94-1','C1B');
INSERT INTO "casnumber" VALUES (1219,'90640-95-2','C1B');
INSERT INTO "casnumber" VALUES (1220,'90640-96-3','C1B');
INSERT INTO "casnumber" VALUES (1221,'90640-97-4','C1B');
INSERT INTO "casnumber" VALUES (1222,'90640-99-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1223,'90641-00-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1224,'90641-01-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1225,'90641-02-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1226,'90641-03-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1227,'90641-04-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1228,'90641-05-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1229,'90641-06-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1230,'90641-07-9','C1B');
INSERT INTO "casnumber" VALUES (1231,'90641-08-0','C1B');
INSERT INTO "casnumber" VALUES (1232,'90641-09-1','C1B');
INSERT INTO "casnumber" VALUES (1233,'90641-11-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1234,'90641-12-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1235,'90657-55-9','R2');
INSERT INTO "casnumber" VALUES (1236,'90669-57-1','C1B');
INSERT INTO "casnumber" VALUES (1237,'90669-58-2','C1B');
INSERT INTO "casnumber" VALUES (1238,'90669-59-3','C1B');
INSERT INTO "casnumber" VALUES (1239,'90669-74-2','C1B');
INSERT INTO "casnumber" VALUES (1240,'90669-75-3','C1B');
INSERT INTO "casnumber" VALUES (1241,'90669-76-4','C1B');
INSERT INTO "casnumber" VALUES (1242,'90669-77-5','C1B');
INSERT INTO "casnumber" VALUES (1243,'90669-78-6','C1B');
INSERT INTO "casnumber" VALUES (1244,'90989-38-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1245,'90989-39-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1246,'90989-41-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1247,'90989-42-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1248,'91-08-7','C2');
INSERT INTO "casnumber" VALUES (1249,'91-20-3','C2');
INSERT INTO "casnumber" VALUES (1250,'91-22-5','C1B M2');
INSERT INTO "casnumber" VALUES (1251,'91-23-6','C1B');
INSERT INTO "casnumber" VALUES (1252,'91-59-8','C1A');
INSERT INTO "casnumber" VALUES (1253,'91-94-1','C1B');
INSERT INTO "casnumber" VALUES (1254,'91-95-2','C1B M2');
INSERT INTO "casnumber" VALUES (1255,'91079-47-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1256,'91082-50-7','C1B');
INSERT INTO "casnumber" VALUES (1257,'91082-52-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1258,'91082-53-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1259,'91697-23-3','C1B');
INSERT INTO "casnumber" VALUES (1260,'91697-41-5','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1261,'91770-57-9','C1B');
INSERT INTO "casnumber" VALUES (1262,'91995-14-1','C1B');
INSERT INTO "casnumber" VALUES (1263,'91995-15-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1264,'91995-16-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1265,'91995-17-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1266,'91995-18-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1267,'91995-20-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1268,'91995-31-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1269,'91995-34-5','C1B');
INSERT INTO "casnumber" VALUES (1270,'91995-35-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1271,'91995-38-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1272,'91995-39-0','C1B');
INSERT INTO "casnumber" VALUES (1273,'91995-40-3','C1B');
INSERT INTO "casnumber" VALUES (1274,'91995-41-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1275,'91995-42-5','C1B');
INSERT INTO "casnumber" VALUES (1276,'91995-45-8','C1B');
INSERT INTO "casnumber" VALUES (1277,'91995-48-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1278,'91995-49-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1279,'91995-50-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1280,'91995-51-6','C1B');
INSERT INTO "casnumber" VALUES (1281,'91995-52-7','C1B');
INSERT INTO "casnumber" VALUES (1282,'91995-53-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1283,'91995-54-9','C1B');
INSERT INTO "casnumber" VALUES (1284,'91995-61-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1285,'91995-66-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1286,'91995-68-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1287,'91995-73-2','C1B');
INSERT INTO "casnumber" VALUES (1288,'91995-75-4','C1B');
INSERT INTO "casnumber" VALUES (1289,'91995-76-5','C1B');
INSERT INTO "casnumber" VALUES (1290,'91995-77-6','C1B');
INSERT INTO "casnumber" VALUES (1291,'91995-78-7','C1B');
INSERT INTO "casnumber" VALUES (1292,'91995-79-8','C1B');
INSERT INTO "casnumber" VALUES (1293,'92-67-1','C1A');
INSERT INTO "casnumber" VALUES (1294,'92-87-5','C1A');
INSERT INTO "casnumber" VALUES (1295,'92-93-3','C1B');
INSERT INTO "casnumber" VALUES (1296,'92045-12-0','C1B');
INSERT INTO "casnumber" VALUES (1297,'92045-14-2','C1B');
INSERT INTO "casnumber" VALUES (1298,'92045-15-3','C1A M1B');
INSERT INTO "casnumber" VALUES (1299,'92045-16-4','C1A M1B');
INSERT INTO "casnumber" VALUES (1300,'92045-17-5','C1A M1B');
INSERT INTO "casnumber" VALUES (1301,'92045-18-6','C1A M1B');
INSERT INTO "casnumber" VALUES (1302,'92045-19-7','C1A M1B');
INSERT INTO "casnumber" VALUES (1303,'92045-20-0','C1A M1B');
INSERT INTO "casnumber" VALUES (1304,'92045-22-2','C1A M1B');
INSERT INTO "casnumber" VALUES (1305,'92045-23-3','C1A M1B');
INSERT INTO "casnumber" VALUES (1306,'92045-29-9','C1B');
INSERT INTO "casnumber" VALUES (1307,'92045-42-6','C1B');
INSERT INTO "casnumber" VALUES (1308,'92045-43-7','C1B');
INSERT INTO "casnumber" VALUES (1309,'92045-49-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1310,'92045-50-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1311,'92045-51-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1312,'92045-52-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1313,'92045-53-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1314,'92045-55-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1315,'92045-57-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1316,'92045-58-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1317,'92045-59-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1318,'92045-60-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1319,'92045-61-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1320,'92045-62-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1321,'92045-63-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1322,'92045-64-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1323,'92045-65-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1324,'92045-71-1','C1B');
INSERT INTO "casnumber" VALUES (1325,'92045-72-2','C1B');
INSERT INTO "casnumber" VALUES (1326,'92045-77-7','C1B');
INSERT INTO "casnumber" VALUES (1327,'92045-80-2','C1A M1B');
INSERT INTO "casnumber" VALUES (1328,'92061-86-4','C1B');
INSERT INTO "casnumber" VALUES (1329,'92061-92-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1330,'92061-93-3','C1B');
INSERT INTO "casnumber" VALUES (1331,'92061-94-4','C1B');
INSERT INTO "casnumber" VALUES (1332,'92061-97-7','C1B');
INSERT INTO "casnumber" VALUES (1333,'92062-00-5','C1B');
INSERT INTO "casnumber" VALUES (1334,'92062-04-9','C1B');
INSERT INTO "casnumber" VALUES (1335,'92062-09-4','C1B');
INSERT INTO "casnumber" VALUES (1336,'92062-10-7','C1B');
INSERT INTO "casnumber" VALUES (1337,'92062-11-8','C1B');
INSERT INTO "casnumber" VALUES (1338,'92062-15-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1339,'92062-20-9','C1B');
INSERT INTO "casnumber" VALUES (1340,'92062-22-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1341,'92062-26-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1342,'92062-27-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1343,'92062-28-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1344,'92062-29-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1345,'92062-33-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1346,'92062-34-5','C1B');
INSERT INTO "casnumber" VALUES (1347,'92062-36-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1348,'92128-94-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1349,'92129-09-4','C1B');
INSERT INTO "casnumber" VALUES (1350,'92129-57-2','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1351,'92201-59-7','C1B');
INSERT INTO "casnumber" VALUES (1352,'92201-60-0','C1B');
INSERT INTO "casnumber" VALUES (1353,'92201-97-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1354,'92704-08-0','C1B');
INSERT INTO "casnumber" VALUES (1355,'93107-30-3','R2');
INSERT INTO "casnumber" VALUES (1356,'93165-19-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1357,'93165-55-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1358,'93571-75-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1359,'93572-29-3','C1B M1B');
INSERT INTO "casnumber" VALUES (1360,'93572-35-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1361,'93572-36-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1362,'93572-43-1','C1B');
INSERT INTO "casnumber" VALUES (1363,'93629-90-4','M2');
INSERT INTO "casnumber" VALUES (1364,'93763-10-1','C1B');
INSERT INTO "casnumber" VALUES (1365,'93763-11-2','C1B');
INSERT INTO "casnumber" VALUES (1366,'93763-33-8','C1B M1B');
INSERT INTO "casnumber" VALUES (1367,'93763-34-9','C1B M1B');
INSERT INTO "casnumber" VALUES (1368,'93763-38-3','C1B');
INSERT INTO "casnumber" VALUES (1369,'93763-85-0','C1B');
INSERT INTO "casnumber" VALUES (1370,'93821-38-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1371,'93821-66-0','C1B');
INSERT INTO "casnumber" VALUES (1372,'93920-09-3','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1373,'93920-10-6','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1374,'93924-31-3','C1B');
INSERT INTO "casnumber" VALUES (1375,'93924-32-4','C1B');
INSERT INTO "casnumber" VALUES (1376,'93924-33-5','C1B');
INSERT INTO "casnumber" VALUES (1377,'93924-61-9','C1B');
INSERT INTO "casnumber" VALUES (1378,'93983-68-7','C1A M2 R1B');
INSERT INTO "casnumber" VALUES (1379,'94-59-7','C1B M2');
INSERT INTO "casnumber" VALUES (1380,'94114-03-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1381,'94114-13-3','C1B');
INSERT INTO "casnumber" VALUES (1382,'94114-29-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1383,'94114-40-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1384,'94114-46-2','C1B');
INSERT INTO "casnumber" VALUES (1385,'94114-47-3','C1B');
INSERT INTO "casnumber" VALUES (1386,'94114-48-4','C1B');
INSERT INTO "casnumber" VALUES (1387,'94114-52-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1388,'94114-53-1','C1B M1B');
INSERT INTO "casnumber" VALUES (1389,'94114-54-2','C1B M1B');
INSERT INTO "casnumber" VALUES (1390,'94114-55-3','C1B');
INSERT INTO "casnumber" VALUES (1391,'94114-56-4','C1B M1B');
INSERT INTO "casnumber" VALUES (1392,'94114-57-5','C1B M1B');
INSERT INTO "casnumber" VALUES (1393,'94114-58-6','C2');
INSERT INTO "casnumber" VALUES (1394,'94114-59-7','C2');
INSERT INTO "casnumber" VALUES (1395,'94247-67-3','M2');
INSERT INTO "casnumber" VALUES (1396,'94361-06-5','R1B');
INSERT INTO "casnumber" VALUES (1397,'94551-87-8','C1A M2 R1A');
INSERT INTO "casnumber" VALUES (1398,'94723-86-1','R1B');
INSERT INTO "casnumber" VALUES (1399,'94733-08-1','C1B');
INSERT INTO "casnumber" VALUES (1400,'94733-09-2','C1B');
INSERT INTO "casnumber" VALUES (1401,'94733-15-0','C1B');
INSERT INTO "casnumber" VALUES (1402,'94733-16-1','C1B');
INSERT INTO "casnumber" VALUES (1403,'95-06-7','C1B');
INSERT INTO "casnumber" VALUES (1404,'95-53-4','C1B');
INSERT INTO "casnumber" VALUES (1405,'95-54-5','C2 M2');
INSERT INTO "casnumber" VALUES (1406,'95-55-6','M2');
INSERT INTO "casnumber" VALUES (1407,'95-69-2','C1B M2');
INSERT INTO "casnumber" VALUES (1408,'95-80-7','C1B M2 R2');
INSERT INTO "casnumber" VALUES (1409,'95009-23-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1410,'95371-04-3','C1B');
INSERT INTO "casnumber" VALUES (1411,'95371-05-4','C1B');
INSERT INTO "casnumber" VALUES (1412,'95371-07-6','C1B');
INSERT INTO "casnumber" VALUES (1413,'95371-08-7','C1B');
INSERT INTO "casnumber" VALUES (1414,'95465-89-7','C1A M1B');
INSERT INTO "casnumber" VALUES (1415,'96-09-3','C1B');
INSERT INTO "casnumber" VALUES (1416,'96-12-8','C1B M1B R1A');
INSERT INTO "casnumber" VALUES (1417,'96-13-9','C1B R2');
INSERT INTO "casnumber" VALUES (1418,'96-18-4','C1B R1B');
INSERT INTO "casnumber" VALUES (1419,'96-23-1','C1B');
INSERT INTO "casnumber" VALUES (1420,'96-29-7','C2');
INSERT INTO "casnumber" VALUES (1421,'96-45-7','R1B');
INSERT INTO "casnumber" VALUES (1422,'96314-26-0','R2');
INSERT INTO "casnumber" VALUES (1423,'96690-55-0','C1B M1B');
INSERT INTO "casnumber" VALUES (1424,'97-56-3','C1B');
INSERT INTO "casnumber" VALUES (1425,'97-99-4','R1B');
INSERT INTO "casnumber" VALUES (1426,'97488-73-8','C1B');
INSERT INTO "casnumber" VALUES (1427,'97488-74-9','C1B');
INSERT INTO "casnumber" VALUES (1428,'97488-95-4','C1B');
INSERT INTO "casnumber" VALUES (1429,'97488-96-5','C1B');
INSERT INTO "casnumber" VALUES (1430,'97675-85-9','C1B');
INSERT INTO "casnumber" VALUES (1431,'97675-86-0','C1B');
INSERT INTO "casnumber" VALUES (1432,'97675-87-1','C1B');
INSERT INTO "casnumber" VALUES (1433,'97675-88-2','C2');
INSERT INTO "casnumber" VALUES (1434,'97722-04-8','C1B');
INSERT INTO "casnumber" VALUES (1435,'97722-06-0','C1B');
INSERT INTO "casnumber" VALUES (1436,'97722-08-2','C1B');
INSERT INTO "casnumber" VALUES (1437,'97722-09-3','C1B');
INSERT INTO "casnumber" VALUES (1438,'97722-10-6','C1B');
INSERT INTO "casnumber" VALUES (1439,'97722-19-5','C1A M1B');
INSERT INTO "casnumber" VALUES (1440,'97862-76-5','C1B');
INSERT INTO "casnumber" VALUES (1441,'97862-77-6','C1B');
INSERT INTO "casnumber" VALUES (1442,'97862-78-7','C1B');
INSERT INTO "casnumber" VALUES (1443,'97862-81-2','C1B');
INSERT INTO "casnumber" VALUES (1444,'97862-82-3','C1B');
INSERT INTO "casnumber" VALUES (1445,'97862-83-4','C1B');
INSERT INTO "casnumber" VALUES (1446,'97862-97-0','C1B');
INSERT INTO "casnumber" VALUES (1447,'97862-98-1','C1B');
INSERT INTO "casnumber" VALUES (1448,'97863-04-2','C1B');
INSERT INTO "casnumber" VALUES (1449,'97863-05-3','C1B');
INSERT INTO "casnumber" VALUES (1450,'97863-06-4','C1B');
INSERT INTO "casnumber" VALUES (1451,'97926-43-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1452,'97926-59-5','C1B');
INSERT INTO "casnumber" VALUES (1453,'97926-68-6','C1B');
INSERT INTO "casnumber" VALUES (1454,'97926-70-0','C1B');
INSERT INTO "casnumber" VALUES (1455,'97926-71-1','C1B');
INSERT INTO "casnumber" VALUES (1456,'97926-76-6','C1B');
INSERT INTO "casnumber" VALUES (1457,'97926-77-7','C1B');
INSERT INTO "casnumber" VALUES (1458,'97926-78-8','C1B');
INSERT INTO "casnumber" VALUES (1459,'98-00-0','C2');
INSERT INTO "casnumber" VALUES (1460,'98-01-1','C2');
INSERT INTO "casnumber" VALUES (1461,'98-07-7','C1B');
INSERT INTO "casnumber" VALUES (1462,'98-54-4','R2');
INSERT INTO "casnumber" VALUES (1463,'98-73-7','R1B');
INSERT INTO "casnumber" VALUES (1464,'98-87-3','C2');
INSERT INTO "casnumber" VALUES (1465,'98-95-3','C2 R1B');
INSERT INTO "casnumber" VALUES (1466,'98219-46-6','C1B M1B');
INSERT INTO "casnumber" VALUES (1467,'98219-47-7','C1B M1B');
INSERT INTO "casnumber" VALUES (1468,'98219-64-8','C1B');
INSERT INTO "casnumber" VALUES (1469,'99-55-8','C2');
INSERT INTO "casnumber" VALUES (1470,'99105-77-8','R2');
INSERT INTO "casnumber" VALUES (1471,'993-16-8','R2');
INSERT INTO "casnumber" VALUES (1472,'99464-83-2','M2');
INSERT INTO "casnumber" VALUES (1473,'99610-72-7','R2');
INSERT INTO "category" VALUES (1,'Antibody');
INSERT INTO "category" VALUES (2,'Cell Culture Medium & supplement');
INSERT INTO "category" VALUES (3,'Drug');
INSERT INTO "category" VALUES (4,'Cellular Growth Factor');
INSERT INTO "category" VALUES (5,'Matrix / Coating');
INSERT INTO "category" VALUES (6,'Comercial Kit');
INSERT INTO "category" VALUES (7,'Fluorescent Probe');
INSERT INTO "category" VALUES (8,'Cellular Viability Reagent');
INSERT INTO "category" VALUES (9,'Cleaning Product');
INSERT INTO "category" VALUES (10,'Maintenance, Calibration Reagent');
INSERT INTO "entity" VALUES (1,'sample entity','you can delete me, I am just a sample entity');
INSERT INTO "entitypeople" VALUES (1,1);
INSERT INTO "hazardstatement" VALUES (1,'.May cause endocrine disruption in humans.','EUH380',NULL);
INSERT INTO "hazardstatement" VALUES (2,'.Suspected of causing endocrine disruption in humans.','EUH381',NULL);
INSERT INTO "hazardstatement" VALUES (3,'.May cause endocrine disruption in the environment.','EUH430',NULL);
INSERT INTO "hazardstatement" VALUES (4,'.Suspected of causing endocrine disruption in the environment.','EUH431',NULL);
INSERT INTO "hazardstatement" VALUES (5,'.Accumulates in the environment and living organisms including in humans.','EUH440',NULL);
INSERT INTO "hazardstatement" VALUES (6,'.Strongly accumulates in the environment and living organisms including in humans.','EUH441',NULL);
INSERT INTO "hazardstatement" VALUES (7,'.Can cause long-lasting and diffuse contamination of water resources.','EUH450',NULL);
INSERT INTO "hazardstatement" VALUES (8,'.Can cause very long-lasting and diffuse contamination of water resources.','EUH451',NULL);
INSERT INTO "permission" VALUES (1,1,'all','all',-1);
INSERT INTO "permission" VALUES (2,1,'all','all',1);
INSERT INTO "permission" VALUES (3,1,'w','products',1);
INSERT INTO "permission" VALUES (4,1,'w','rproducts',1);
INSERT INTO "person" VALUES (1,'admin@chimitheque.fr','$2a$10$Qam544xEod4pHak1s7PVMuT2kZoJpwZfI/7BDOEE9V5UG0B5ro7c6','b30f1434f5a0606d6ca3dda56da4c5d5');
INSERT INTO "personentities" VALUES (1,1);
INSERT INTO "precautionarystatement" VALUES (1,'.Absorb spillage to prevent material damage.','P390');
INSERT INTO "precautionarystatement" VALUES (2,'.Avoid breathing dust/fume/gas/mist/vapours/spray.','P261');
INSERT INTO "precautionarystatement" VALUES (3,'.Avoid contact during pregnancy/while nursing.','P263');
INSERT INTO "precautionarystatement" VALUES (4,'.Avoid release to the environment.','P273');
INSERT INTO "precautionarystatement" VALUES (5,'.Brush off loose particles from skin.','P335');
INSERT INTO "precautionarystatement" VALUES (6,'.Brush off loose particles from skin. Immese in cool water/wrap in wet bandages.','P335+P334');
INSERT INTO "precautionarystatement" VALUES (7,'.Call a POISON CENTER or doctor/physician if you feel unwell.','P312');
INSERT INTO "precautionarystatement" VALUES (8,'.Call a POISON CENTER or doctor/physician.','P311');
INSERT INTO "precautionarystatement" VALUES (9,'.Collect spillage.','P391');
INSERT INTO "precautionarystatement" VALUES (10,'.Contaminated work clothing should not be allowed out of the workplace.','P272');
INSERT INTO "precautionarystatement" VALUES (11,'.Dispose of contents/container to…','P501');
INSERT INTO "precautionarystatement" VALUES (12,'.Do no eat','P270');
INSERT INTO "precautionarystatement" VALUES (13,'.Do not allow contact with air.','P222');
INSERT INTO "precautionarystatement" VALUES (14,'.Do not breathe dust/fume/gas/mist/vapours/spray.','P260');
INSERT INTO "precautionarystatement" VALUES (15,'.Do not expose ot temperatures exceeding 50°C/ 122°F.','P412');
INSERT INTO "precautionarystatement" VALUES (16,'.DO NOT fight fire when fire reaches explosives.','P373');
INSERT INTO "precautionarystatement" VALUES (17,'.Do not get in eyes','P262');
INSERT INTO "precautionarystatement" VALUES (18,'.Do not handle until all safety precautions have been read and understood.','P202');
INSERT INTO "precautionarystatement" VALUES (19,'.Do NOT induce vomiting.','P331');
INSERT INTO "precautionarystatement" VALUES (20,'.Do not spray on an open flame or other ignition source.','P211');
INSERT INTO "precautionarystatement" VALUES (21,'.Do not subject to grinding/shock/…/friction.','P250');
INSERT INTO "precautionarystatement" VALUES (22,'.Eliminate all ignition sources if safe to do so.','P381');
INSERT INTO "precautionarystatement" VALUES (23,'.Evacuate area.','P380');
INSERT INTO "precautionarystatement" VALUES (24,'.Explosion risk in case of fire.','P372');
INSERT INTO "precautionarystatement" VALUES (25,'.Fight fire remotely due to the risk of explosion.','P375');
INSERT INTO "precautionarystatement" VALUES (26,'.Fight fire with normal precautions from a reasonable distance','P374');
INSERT INTO "precautionarystatement" VALUES (27,'.Gently wash with plenty of soap and water.','P350');
INSERT INTO "precautionarystatement" VALUES (28,'.Get immediate medical advice/attention.','P315');
INSERT INTO "precautionarystatement" VALUES (29,'.Get medical advice/attention if you feel unwell.','P314');
INSERT INTO "precautionarystatement" VALUES (30,'.Get medical advice/attention.','P313');
INSERT INTO "precautionarystatement" VALUES (31,'.Ground/bond container and receiving equipment.','P240');
INSERT INTO "precautionarystatement" VALUES (32,'.Handle under inert gas.','P231');
INSERT INTO "precautionarystatement" VALUES (33,'.Handle under inert gas. Protect from moisture.','P231+P232');
INSERT INTO "precautionarystatement" VALUES (34,'.If breathing is difficult','P341');
INSERT INTO "precautionarystatement" VALUES (35,'.If experiencing respiratory symptoms:','P342');
INSERT INTO "precautionarystatement" VALUES (36,'.If experiencing respiratory symptoms: Call a POISON CENTER or doctor/physician.','P342+P311');
INSERT INTO "precautionarystatement" VALUES (37,'.IF exposed or concerned:','P308');
INSERT INTO "precautionarystatement" VALUES (38,'.IF exposed or concerned: Get medical advice/attention.','P308+P313');
INSERT INTO "precautionarystatement" VALUES (39,'.IF exposed or if you feel unwell:','P309');
INSERT INTO "precautionarystatement" VALUES (40,'.IF exposed or if you feel unwell: Call a POISON CENTER or doctor/physician.','P309+P311');
INSERT INTO "precautionarystatement" VALUES (41,'.IF exposed:','P307');
INSERT INTO "precautionarystatement" VALUES (42,'.IF exposed: Call a POISON CENTER or doctor/physician.','P307+P311');
INSERT INTO "precautionarystatement" VALUES (43,'.If eye irritation persists:','P337');
INSERT INTO "precautionarystatement" VALUES (44,'.If eye irritation persists: Get medical advice/attention.','P337+P313');
INSERT INTO "precautionarystatement" VALUES (45,'.IF IN EYES:','P305');
INSERT INTO "precautionarystatement" VALUES (46,'.IF IN EYES: Rinse cautiously with water for several minuts. Remove contact lenses','P305+P351+P338');
INSERT INTO "precautionarystatement" VALUES (47,'.IF INHALED:','P304');
INSERT INTO "precautionarystatement" VALUES (48,'.IF INHALED: Call a POISON CENTER or doctor/physician if you feel unwell.','P304+P312');
INSERT INTO "precautionarystatement" VALUES (49,'.IF INHALED: If breathing is difficult','P304+P341');
INSERT INTO "precautionarystatement" VALUES (50,'.IF INHALED: Remove to fresh air and keep at rest in a position comfortable for breathing.','P304+P340');
INSERT INTO "precautionarystatement" VALUES (51,'.If medical advice is needed','P101');
INSERT INTO "precautionarystatement" VALUES (52,'.IF ON CLOTHING:','P306');
INSERT INTO "precautionarystatement" VALUES (53,'.IF ON CLOTHING: rinse immediately contaminated clothing and skin with plenty of water before removing clothes.','P306+P360');
INSERT INTO "precautionarystatement" VALUES (54,'.IF ON SKIN (or hair): Remove/Take off immediately all contaminated clothing. Rinse skin with water/shower.','P303+P361+P353');
INSERT INTO "precautionarystatement" VALUES (55,'.IF ON SKIN:','P302');
INSERT INTO "precautionarystatement" VALUES (56,'.IF ON SKIN:','P303');
INSERT INTO "precautionarystatement" VALUES (57,'.IF ON SKIN: Gently wash with plenty of soap and water.','P302+P350');
INSERT INTO "precautionarystatement" VALUES (58,'.IF ON SKIN: Immerse in cool water/wrap in wet bandages.','P302+P334');
INSERT INTO "precautionarystatement" VALUES (59,'.IF ON SKIN: Wash with plenty of soap and water.','P302+P352');
INSERT INTO "precautionarystatement" VALUES (60,'.If skin irritation occurs:','P332');
INSERT INTO "precautionarystatement" VALUES (61,'.If skin irritation occurs: Get medical advice/attention.','P332+P313');
INSERT INTO "precautionarystatement" VALUES (62,'.If skin irritation or rash occurs:','P333');
INSERT INTO "precautionarystatement" VALUES (63,'.If skin irritation or rash occurs: Get medical advice/attention.','P333+P313');
INSERT INTO "precautionarystatement" VALUES (64,'.IF SWALLOWED:','P301');
INSERT INTO "precautionarystatement" VALUES (65,'.IF SWALLOWED: Call a POISON CENTER or doctor/physician if you feel unwell.','P301+P312');
INSERT INTO "precautionarystatement" VALUES (66,'.IF SWALLOWED: Immediately call a POISON CENTER or doctor/physician.','P301+P310');
INSERT INTO "precautionarystatement" VALUES (67,'.IF SWALLOWED: rinse mouth. Do NOT induce vomiting.','P301+P330+P331');
INSERT INTO "precautionarystatement" VALUES (68,'.Immediately call a POISON CENTER or doctor/physician.','P310');
INSERT INTO "precautionarystatement" VALUES (69,'.Immerse in cool water/wrap in wet bandages.','P334');
INSERT INTO "precautionarystatement" VALUES (70,'.In case of fire:','P370');
INSERT INTO "precautionarystatement" VALUES (71,'.In case of fire: Evacuate area.','P370+P380');
INSERT INTO "precautionarystatement" VALUES (72,'.In case of fire: Evacuate area. Fight fire remotely due to the risk of explosion.','P370+P380+P375');
INSERT INTO "precautionarystatement" VALUES (73,'.In case of fire: Stop leak if safe to do so.','P370+P376');
INSERT INTO "precautionarystatement" VALUES (74,'.In case of fire: Use… for extinction.','P370+P378');
INSERT INTO "precautionarystatement" VALUES (75,'.In case of inadequate ventilation wear respiratory protection.','P285');
INSERT INTO "precautionarystatement" VALUES (76,'.In case of major fire and large quantities:','P371');
INSERT INTO "precautionarystatement" VALUES (77,'.In case of major fire and large quantities: Evacuate area. Fight fire remotely due to the risk of explosion.','P371+P380+P375');
INSERT INTO "precautionarystatement" VALUES (78,'.Keep away from any possible contact with water','P223');
INSERT INTO "precautionarystatement" VALUES (79,'.Keep away from heat/sparks/open flames/hot surfaces. – No smoking.','P210');
INSERT INTO "precautionarystatement" VALUES (80,'.Keep container tightly closed.','P233');
INSERT INTO "precautionarystatement" VALUES (81,'.Keep cool.','P235');
INSERT INTO "precautionarystatement" VALUES (82,'.Keep cool. Protect from sunlight.','P235+P410');
INSERT INTO "precautionarystatement" VALUES (83,'.Keep only in original container.','P234');
INSERT INTO "precautionarystatement" VALUES (84,'.Keep out of reach of children.','P102');
INSERT INTO "precautionarystatement" VALUES (85,'.Keep reduction valves free from grease and oil.','P244');
INSERT INTO "precautionarystatement" VALUES (86,'.Keep wetted with…','P230');
INSERT INTO "precautionarystatement" VALUES (87,'.Keep/Store away from clothing/…/combustible materials.','P220');
INSERT INTO "precautionarystatement" VALUES (88,'.Leaking gas fire - Do not extinguish','P377');
INSERT INTO "precautionarystatement" VALUES (89,'.Maintain air gap between stacks/pallets.','P407');
INSERT INTO "precautionarystatement" VALUES (90,'.Obtain special instructions before use.','P201');
INSERT INTO "precautionarystatement" VALUES (91,'.Pressurized container: Do not pierce or burn','P251');
INSERT INTO "precautionarystatement" VALUES (92,'.Protect from moisture.','P232');
INSERT INTO "precautionarystatement" VALUES (93,'.Protect from sunlight.','P410');
INSERT INTO "precautionarystatement" VALUES (94,'.Protect from sunlight. Do no expose to temperatures exceeding 50°C/ 122°F.','P410+P412');
INSERT INTO "precautionarystatement" VALUES (95,'.Protect from sunlight. Store in a well-ventilated place.','P410+P403');
INSERT INTO "precautionarystatement" VALUES (96,'.Read label before use.','P103');
INSERT INTO "precautionarystatement" VALUES (97,'.Remove contact lenses','P338');
INSERT INTO "precautionarystatement" VALUES (98,'.Remove to fresh air and keep at rest in a position comfortable for breathing.','P340');
INSERT INTO "precautionarystatement" VALUES (99,'.Remove/Take off immediately all contaminated clothing.','P361');
INSERT INTO "precautionarystatement" VALUES (100,'.Rinse cautiously with water for several minutes.','P351');
INSERT INTO "precautionarystatement" VALUES (101,'.Rinse immediately contaminated clothing and skin with plenty of water before removing clothes.','P360');
INSERT INTO "precautionarystatement" VALUES (102,'.Rinse mouth.','P330');
INSERT INTO "precautionarystatement" VALUES (103,'.Rinse skin with water/shower.','P353');
INSERT INTO "precautionarystatement" VALUES (104,'.Specific measures (see … on this label).','P322');
INSERT INTO "precautionarystatement" VALUES (105,'.Specific treatment (see … on this label).','P321');
INSERT INTO "precautionarystatement" VALUES (106,'.Specific treatment is urgent (see… on this label).','P320');
INSERT INTO "precautionarystatement" VALUES (107,'.Stop leak if safe to do so.','P376');
INSERT INTO "precautionarystatement" VALUES (108,'.Store at temperatures not exceeding…°C/…°F.','P411');
INSERT INTO "precautionarystatement" VALUES (109,'.Store at temperatures not exceeding…°C/…°F. Keep cool.','P411+P235');
INSERT INTO "precautionarystatement" VALUES (110,'.Store aways from other materials.','P420');
INSERT INTO "precautionarystatement" VALUES (111,'.Store bulk masses greater than … kg/… lbs at temperatures not exceeding …°C/…°F.','P413');
INSERT INTO "precautionarystatement" VALUES (112,'.Store contents under …','P422');
INSERT INTO "precautionarystatement" VALUES (113,'.Store in a closed container.','P404');
INSERT INTO "precautionarystatement" VALUES (114,'.Store in a dry place.','P402');
INSERT INTO "precautionarystatement" VALUES (115,'.Store in a dry place. Store in a closed container.','P402+P404');
INSERT INTO "precautionarystatement" VALUES (116,'.Store in a well-ventilated place.','P403');
INSERT INTO "precautionarystatement" VALUES (117,'.Store in a well-ventilated place. Keep container tightly closed.','P403+P233');
INSERT INTO "precautionarystatement" VALUES (118,'.Store in a well-ventilated place. Keep cool.','P403+P235');
INSERT INTO "precautionarystatement" VALUES (119,'.Store in corrosive resistant/… container with a resistant inner liner.','P406');
INSERT INTO "precautionarystatement" VALUES (120,'.Store locked up.','P405');
INSERT INTO "precautionarystatement" VALUES (121,'.Store…','P401');
INSERT INTO "precautionarystatement" VALUES (122,'.Take any precaution to avoid mixing with combustibles…','P221');
INSERT INTO "precautionarystatement" VALUES (123,'.Take off contaminated clothing and wash before reuse.','P362');
INSERT INTO "precautionarystatement" VALUES (124,'.Take precautionary measures against static discharge.','P243');
INSERT INTO "precautionarystatement" VALUES (125,'.Thaw frosted parts with lukewarm water. Do no rub affected area.','P336');
INSERT INTO "precautionarystatement" VALUES (126,'.Use explosion-proof electrical/ventilating/lighting/…/ equipment.','P241');
INSERT INTO "precautionarystatement" VALUES (127,'.Use only non-sparking tools.','P242');
INSERT INTO "precautionarystatement" VALUES (128,'.Use only outdoors or in a well-ventilated area.','P271');
INSERT INTO "precautionarystatement" VALUES (129,'.Use personal protective equipment as required.','P281');
INSERT INTO "precautionarystatement" VALUES (130,'.Use… for extinction.','P378');
INSERT INTO "precautionarystatement" VALUES (131,'.Wash … thoroughly after handling.','P264');
INSERT INTO "precautionarystatement" VALUES (132,'.Wash contaminated clothing before reuse.','P363');
INSERT INTO "precautionarystatement" VALUES (133,'.Wash with plenty of soap and water.','P352');
INSERT INTO "precautionarystatement" VALUES (134,'.Wear cold insulating gloves/face shield/eye protection.','P282');
INSERT INTO "precautionarystatement" VALUES (135,'.Wear fire/flame resistant/retardant clothing.','P283');
INSERT INTO "precautionarystatement" VALUES (136,'.Wear protective gloves/protective clothing/eye protection/face protection.','P280');
INSERT INTO "precautionarystatement" VALUES (137,'.Wear respiratory protection.','P284');
INSERT INTO "producer" VALUES (1,'Abcam');
INSERT INTO "producer" VALUES (2,'Acros Organics');
INSERT INTO "producer" VALUES (3,'Ajinomoto');
INSERT INTO "producer" VALUES (4,'Biological Industries');
INSERT INTO "producer" VALUES (5,'Bio-Rad');
INSERT INTO "producer" VALUES (6,'Biosolve');
INSERT INTO "producer" VALUES (7,'Calbiochem');
INSERT INTO "producer" VALUES (8,'Carbosynth');
INSERT INTO "producer" VALUES (9,'Corning');
INSERT INTO "producer" VALUES (10,'Dutcher');
INSERT INTO "producer" VALUES (11,'Enzo Lifesciences');
INSERT INTO "producer" VALUES (12,'Eurobio');
INSERT INTO "producer" VALUES (13,'GE Healthcare');
INSERT INTO "producer" VALUES (14,'Gibco');
INSERT INTO "producer" VALUES (15,'Graeger');
INSERT INTO "producer" VALUES (16,'Interscience');
INSERT INTO "producer" VALUES (17,'Invitrogen');
INSERT INTO "producer" VALUES (18,'Life Technologies');
INSERT INTO "producer" VALUES (19,'Mettler Toledo');
INSERT INTO "producer" VALUES (20,'Millipore');
INSERT INTO "producer" VALUES (21,'Molecular Probes');
INSERT INTO "producer" VALUES (22,'MP Biomedicals');
INSERT INTO "producer" VALUES (23,'Novo Nordisk');
INSERT INTO "producer" VALUES (24,'OriGene');
INSERT INTO "producer" VALUES (25,'OzBiosciences');
INSERT INTO "producer" VALUES (26,'Panpharma');
INSERT INTO "producer" VALUES (27,'PanReach AppliChem');
INSERT INTO "producer" VALUES (28,'Peprotech');
INSERT INTO "producer" VALUES (29,'Promega');
INSERT INTO "producer" VALUES (30,'R&D Systems');
INSERT INTO "producer" VALUES (31,'Santa Cruz');
INSERT INTO "producer" VALUES (32,'Selleckchem');
INSERT INTO "producer" VALUES (33,'Merck / Sigma');
INSERT INTO "producer" VALUES (34,'StemCell');
INSERT INTO "producer" VALUES (35,'StemPro');
INSERT INTO "producer" VALUES (36,'ThermoFisher');
INSERT INTO "producer" VALUES (37,'TheWell Bioscience');
INSERT INTO "producer" VALUES (38,'Trevigen');
INSERT INTO "signalword" VALUES (1,'danger');
INSERT INTO "signalword" VALUES (2,'warning');
INSERT INTO "supplier" VALUES (1,'Abcam');
INSERT INTO "supplier" VALUES (2,'Acros Organics');
INSERT INTO "supplier" VALUES (3,'Ajinomoto');
INSERT INTO "supplier" VALUES (4,'AMSBio');
INSERT INTO "supplier" VALUES (5,'Biological Industries');
INSERT INTO "supplier" VALUES (6,'Bio-Rad');
INSERT INTO "supplier" VALUES (7,'Biosolve');
INSERT INTO "supplier" VALUES (8,'Calbiochem');
INSERT INTO "supplier" VALUES (9,'Carbosynth');
INSERT INTO "supplier" VALUES (10,'CliniSciences');
INSERT INTO "supplier" VALUES (11,'Corning');
INSERT INTO "supplier" VALUES (12,'Dutcher');
INSERT INTO "supplier" VALUES (13,'Enzo Lifesciences');
INSERT INTO "supplier" VALUES (14,'Eurobio');
INSERT INTO "supplier" VALUES (15,'GE Healthcare');
INSERT INTO "supplier" VALUES (16,'Gibco');
INSERT INTO "supplier" VALUES (17,'Graeger');
INSERT INTO "supplier" VALUES (18,'Interchim');
INSERT INTO "supplier" VALUES (19,'Interscience');
INSERT INTO "supplier" VALUES (20,'Invitrogen');
INSERT INTO "supplier" VALUES (21,'Life Technologies');
INSERT INTO "supplier" VALUES (22,'MC2');
INSERT INTO "supplier" VALUES (23,'Merck / Sigma');
INSERT INTO "supplier" VALUES (24,'Mettler Toledo');
INSERT INTO "supplier" VALUES (25,'Millipore ');
INSERT INTO "supplier" VALUES (26,'Molecular Probes');
INSERT INTO "supplier" VALUES (27,'MP Biomedicals');
INSERT INTO "supplier" VALUES (28,'Novo Nordisk');
INSERT INTO "supplier" VALUES (29,'OriGene');
INSERT INTO "supplier" VALUES (30,'OzBiosciences');
INSERT INTO "supplier" VALUES (31,'Panpharma');
INSERT INTO "supplier" VALUES (32,'PanReach AppliChem');
INSERT INTO "supplier" VALUES (33,'Peprotech');
INSERT INTO "supplier" VALUES (34,'Promega');
INSERT INTO "supplier" VALUES (35,'R&D Systems');
INSERT INTO "supplier" VALUES (36,'UGAP');
INSERT INTO "supplier" VALUES (37,'Santa Cruz');
INSERT INTO "supplier" VALUES (38,'Sarstedt');
INSERT INTO "supplier" VALUES (39,'Selleckchem');
INSERT INTO "supplier" VALUES (40,'StemCell');
INSERT INTO "supplier" VALUES (41,'StemPro');
INSERT INTO "supplier" VALUES (42,'ThermoFisher');
INSERT INTO "supplier" VALUES (43,'TheWell Bioscience');
INSERT INTO "supplier" VALUES (44,'Trevigen');
INSERT INTO "supplier" VALUES (45,'VWR');
INSERT INTO "symbol" VALUES (1,'SGH01','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAInSURBVFiFzdi9b45RGMfxz11KNalS0napgVaE0HhLxEtpVEIQxKAbiUhMJCoisTyriYTBLCZGsRCrP8JkkLB4iVlyDL1EU9refZ7raZ3kJPfrub75/a7zWpVSpJSqaoBSGintlVJarzQKJWojo81sqDS4XKUSlcu3LwkuFyoRLh8qCa49UAlw6VDoRUercOlK4T7WtapcNlQHHmfYmgm1CVO4MOPZBow31V4SVDde4i22xrMeXEfVVK5myB4gh/AQVwPqSljbEe/XYVfd9lOgIvAt3AnAS1iBczgV168wVTdOClSAPcMwzmIg4EbRP+u7behZKF6r9q3BTTzFC1wLO49iD/owHioex2nswGpsnC9uU1BYhUE8R8EH3As1DuIYtmAnDsT9SZwPJScxMp8o9RKRtQHSFUk8jBHcxpPIr95QqC+svIxHGKiVDrM4VqpRSik/qqoaxTecwSe8CUWO4Dve4W6o9xFf8Bl9VVV1RgfoDLXfl1J+LhR0bp+nVRjGZoxhLw7jRNhzIwAKXmMCD/AVDVxsRq3ayY/1GEK/6RF+u+k5cTAUGJoxVk1ionaPnjf568HtD6h9GJunY3RjN7qahfobrEYP9Xv0brUuaoCt+VO7oeYGaydcS5N4u+BSlj3ZcKkLxSy4tiytW4Vr62ak2SBLsn1bbLAl3fDWDbosRwQLBV/WQ5W5IP6LY6h/w6VA5YAl2jez1lrBLlhKaaiqP9cJ5Rf+De5Q3HyidwAAAABJRU5ErkJggg==');
INSERT INTO "symbol" VALUES (2,'SGH02','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAIvSURBVFiFzdgxbI5BGMDx36uNJsJApFtFIh2QEIkBtYiYJFKsrDaJqYOofhKRMFhsFhNNMBgkTAaD0KUiBomN1EpYBHWGnvi8vu9r7/2eti65vHfv3T3P/57nuXvfuyqlJCRVVQuk1AqRl1LqP9NKpJxbETKjocLgYi0VaLl49wXBxUIFwsVDBcGFQWEAg1FwYZbCGMajLBfmPkzgUZRbw2IKFzGPrRFw/bpvD/bn8jUkXM719f3A9eu+k3iXA/92Bnub2yYx1NgDfbrvXIYZx8dcThjBExxvPOmGltqLIzmuEt63QSVczc+z/2whSw2ThpbajS+4UgOq59O4gYFSuGaByWb8zKvwN8RXXKiBPc7PLaWx3ARqY37O1CBe5/cvO1huVy+ZnfSX7y9MYxRTNeX32lZj+/sXWNfVnV3g1tT/aJeQ5vAGp3L9eXbjTFv7NzzM9VncSSnNF2lp4MqjNYvcxwEcy+0HcQg32/q8Kndl+YrcgM9Z4YdsrZ21PtvxHT9yv1vNgr8cbiIrnMUmbKu177PwVZjLgKPNt4sCOKzF0ww32aF9CA+yxSZKoTqDlVnucI6lMxhpg76OuxhrKr8oIENyXx/xxQKTE/hUkIdLJ1tlRd3TwtF/KtcuSalVVdUwdvQe+Fd6ljhfl9NzRKT5I8cvq/B+xi3vzFfk+FaqbEUPvEtVuipXBIspX9VLlW4Q/8U1VGe4EKgYsED3tefBgt271y7dUlV/ygHpF8bRglXiwx7BAAAAAElFTkSuQmCC');
INSERT INTO "symbol" VALUES (3,'SGH03','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAJhSURBVFiFzdjNq41RFMfxz/FSXK4iUV4GUjJRMpG8lQnJUF0mTAy8xkApimOEMDA2oSgD5R9gcE0obxO6JkooBroJhRttg7Nu94lzzz37OdvLrt16zrPXs9d3/9Ze+5zzNFJKirRGowlSahaZL6XUe6eZSNGbJeYsDVUMrqxSBZUrn75CcMWgsARTSsEVUwq7sLWUcmXS1wK7iOvd+pcDa5++qVgU1/fxKq4n9wrXa/qW4Bb6MIKE2diPmb3A1VYq7MqAuRQ2YTdeY6CXtNZVaj4uYG0FaLR/D3sc0+vC1d3okwJgsAI0iB+Vz5dxe1TdXLg6UHPCvg2AT2E34VobBaflzD8+2AQPRYqu4kUEPh1KzcKOuPck7CMcQF92nOyVtCquqsg8PI5C2IyHWBFjn8NuzM5Mdu7ZGcGO4k1U5EgF9CNO4QuG4t6x7ALLrhY2RLB9uBMAJ7Ea63A+CuMVlobvidzqzz9fmFtR5jvWtPHZHj4Xww5MNO+vHJNktpTSezxAP26klO618bkZah4JRe/mxslOZSiyLZQ43MHnTPicy1Wr1uavBH6Hsx3Gr+ADZudC1TouKoFv4CX624wtwDBO1oH6HSwDDsvxTetrZ2Hl/jKtg3UYs+pAtQfLg1uldcqPhH2qVanPsL4u1Phg3ayIPdiLg3hu7IAdwqEY24vFtRZdew/wtQLTqW+ptYc7gnWYLPbS8i76jFyo7sBqTFri+T86eS/P/dmV/5W/b7nB/uof3m6D/pNXBBMF/6cvVcaD+C9eQ7WHKwJVBqxg+qp9SvYvy3YtpaZGY+y6QPsJlPiFVobY9AkAAAAASUVORK5CYII=');
INSERT INTO "symbol" VALUES (4,'SGH04','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAFtSURBVFiFzdixLgRBGADgb4UoBYXKA3gAHYU3EKWH0FKuAk8gGm+hvU4oJAqlaDVqiUSCUbjEJe5ys7v/7NnkT66Ynf/bmZ3bf6ZKKQm5qqoGKdUh/aWUugd1Ig2jjugzGhWGix2pwJGLn74gXCwqEBePCsKVQQXgyqE63lcW1eH+8qiW/fSDatFff6iG/faLatB//6jMPKEoLGEX53jEHTaxj0sMcvN1QmEBWzjGLT6QxsQX7nGUO3KNUdjAAa7wOgEyGjdYazqt+auEQzxnQEbjBdtt3rn5nCq3qqp1nGJuStM3XGMwjIc0fKrGV9YKYQXv/o7Ip58X/AQ7WIxaofnLl7Mh5gkX2MNyqb+NrEYjuNXOkMx8jRr3hRoP6wPX6pNUGtfpI14KF1L2RONCC8UoXJHSuiuu6GakbZJetm9Nk/W64c1NOpMjgmnJZ3qoMgnxL46hxuNCUDGwwOkbjawKNqParFXV7++A6xtDLLIHRMAuWAAAAABJRU5ErkJggg==');
INSERT INTO "symbol" VALUES (5,'SGH05','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAI9SURBVFiFzdhPiI1RGMfxz2FmgYVo1CyYhVJISuPPDmFGNwtW2EzKn4TEELKaa2NNdiyUlWxtUGYptiytrRSNIk3GsbinceO+7vvOPe8dp56677k9v+d7nnPOczonxBhlaSE0QYzNLHoxxt6NZiQma+bQzA2VDS5vpjJmLv/0ZYLLC5URLj9UJrh6oDLA1QfVo1+9UD341w+1QJ2exLAG+3AKq9DAGUxgJ1YsFG6gy9k3lb5uibEZQhjHNnxFxEe8w1ucwxfcxxw24GAIYTkCBmOMTSFIulNCKDxbO4N1gEq/P6SsfMdw6hvFDB5hGS5iLYZSRr/hE6bRAikDV2X6sC4B7MZQ13XSAlufII5iBGOllknFNTWGq6W3PJO4ngYygRu4WSoJJTO1N62TXWnqtmK0BNgR3E4DmsQdjJRJRtlMNXAX53EBz7G6BNgAjmEH9hT6dIhfagtjCV5gC67hUgmoA3iNl3iDe7iSQAe7wRWWixBCAyfauj5jo9bOPBRCeNz239kY40yb72lsx5MEth9PY4zvQwgr8aMo7nwrTCWXtWpVGRv+I1vH8SxlaRxLsblKIQ9J6K/aFXiITV1H1mrTMcbZ9o4QwmGc1CrGr/BTa83N4kGMca5T3PmattAjI4uVKhf9hqtUYPsFV6YS9OJcF9S/weqAq6CXVSynTi2iOfxrFe/Fr96R9+X6VjVYXy+8ZYMuyhNBt+CL+qhSBPFfPEN1hssClQcs4/S1W/GFt0r7fVcsvMBWbb8AgnCJLinP5ycAAAAASUVORK5CYII=');
INSERT INTO "symbol" VALUES (6,'SGH06','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAK6SURBVFiFzdhPiFdVFMDxzxsnpTIFNQpJZjEoVEwQyoRYRP82JUQySAYuZITEDBeCuvPnInXhzGAaRTMtDNyMBElUi9m4ECVGI6FVMOuilUG4COO0eBfmj2/m997vd0e7cOG9y7vnfN8555577i0iQpZWFC0Q0coiLyK677SCSL2VQ2ZuqGxweS2V0XL53ZcJLi9URrj8UJnglgcqA1zXUHgc7+EsvsQxbOwWrluoAXyDHXgkjfXhC7zbDVw3UIO4gFWVgjmIjzqF6xTqhWSVNxcVzAq0cKgTuI4CF6cxgr4lhTOG850siMZQSeEr+B29NcBONZVfDba0pXrmPH+Ll7EX7+OxNP56GtuBy1iXxot5P9Lu5xtADWICn6AHn2M3Av9gc/puOo19jXNp7FlM4kJtfQ3cdx39eAPncS4p3IPXUrD34xkcwUZ8hW24hJXJtUO1Flhtn/M9Pk6JdBc+wx8pLfRgP+5gLV7ET7iRIA+keXtxpk74FFEu6RNl2eikRSrQoijeSop/w3Cyzq94CbeTpQaSu99JMXUN2zGOX7ATP0TE3xUK5nH0VEFUtYiYiojpiPgrIkZxFE/jJp7HFA4rF8R3CXImIvZFxPWIuBsRk5VQiyhsnpVL1w0pk+wVPKeMvQ8T7EVlDI5hSzt51a4sFd1nyoUuLYriOJ5Srrgn8LPSnffQi1X4E5twFa9iBquxRunaf/FjREzNEVytt9YKKS00jrH0vi8J2zDnm0ct2AmU8TehjL+VuIUPmqWL9nCFsqxZj5G27pmdt1a52W/FcGcJtj3cIEbxZF2wNO9tfIrVtdNTk4DM0rvaxJcLLkvZkxsua6GYC25ZSutu4Zb1MNKpkgdyfGuq7IEeeOsqfShXBO2UP9RLlcUg/hfXUNVwWaDygGV039zeW10+NmwRLUUx+5yh/QdzLVcJBJ5ddQAAAABJRU5ErkJggg==');
INSERT INTO "symbol" VALUES (7,'SGH07','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAF/SURBVFiFzdghT8NAGMbx/y1g0HMLQWDxJDgCkk+AQhE8BlkDGL4JwczyAXBkCY4vQAhBgiI7xJpwK1fW9nm6ccklNe/7/u7eW9c2xBixjBAKAGIsLPlijPqEIkIsZ+HI6UbZcN6dMu6cv30mnBdlxPlRJlw/KAOuP5QYJycHBsARMAYmwCUwVHHyioELIFbmvbpzchuAmwzsSW2rfDaA0wzsTs4rrwz2M7BruRPyWYBRBnYin10FVcIC8FGB7TWJ/fPXrqAS3KQCGzaOr6kro0rYbYJ6bxufq+/5w4WrBPbQJUfVMZAfgWfjuea6+zC1cht4Y7Zjx55WGg5/idsEDhyoeZiIA7aAXQfqN6wjDjgHvoApi+76Det0CsrAXpi/j+0oqHpYSxzwmKCmwEjNK213AjsEXoFP4MyyWPUsJLh1YMOBagbrkNQR32tyJa7flS/l9a1tsaW+8DYtupJPBIuKr/SjSh3iX3yGyuMsKA/M2L50rpmeNgtC+Lk2jG/Rx4o589viKwAAAABJRU5ErkJggg==');
INSERT INTO "symbol" VALUES (8,'SGH08','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAKJSURBVFiFzdixix1FGADw38QDUbQQqyNewiEYCxNN4ECjkuIaFYLNQQpTCBLkzD8gJsVLOqPGJiBYeGB1SeFhYXEhmCIpTgIpRDAEosWhckXU6AknCUyKN49bn+/tze6OnAsDuzA789v5vvnevg0xRkWOEHogxl6R8WKM3Ru9SEytV2LM0qhiuLIrVXDlyoevEK4sqiCuGApTeBo7SuA6o7AX3yKmdh3PdsV1RU3hzwpq0NbxZBdc1/AtjEAN2lddcq41KsG+qYH9jYfb4lqjEuxWDSxissl4ebCMQbBSg/qp7bjjYbk3c7oGttjpoduiEuz5GthbndKkLaqCu5Qgd/FdOv8FD3XaWF1QCfZawqzhWDo/mnv/2FLUEfUA3kuYL/FyOn87GzZm/rbhm8JH+LmSU6t4pHL9A87gmTa4Hf9+px19hBAmQgjzIYQVnMIGHqt0+QKvVq6ncRAzIYSlEMLZEMKu3PmyQ4kTldWI+lX/MD7GZ5jHJH7ESbyJs/qbYnDP79idF8rc7Tu6mK7hHexJfQLewE7jfxWO5Cd/zvblypiJ/sBzQ32vjun7T1hWudjqCdiH20OTrOJz7MJTqd8reAk3RqCu4fGsCDWqLezHr2mSdcxgFss4nkK4iPcxh8v6myTiazyandONCx8H8Ck+wM3KapxP+Ta43tDfqXM4hweb1MzGha+CuzMUpoWU+MPh+yR3g+XD6nEvpMQfAJaxNIT6EKEpKg9Wj3vR5jv/b/r1a4B6t81KNYPV4w7hL3yfcu+e6ivPf/pnZGvcLC7iAl7vimoOq8dN44kSqHawnEm35RPBVpNv60eVcYj/xWeo0bgiqDKwguGrtgkljhh7Qtg8L3DcB497IINNg8B2AAAAAElFTkSuQmCC');
INSERT INTO "symbol" VALUES (9,'SGH09','image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACYAAAAmCAYAAACoPemuAAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAN1wAADdcBQiibeAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAAI8SURBVFiFzdi7a1VBEMDhb0EjYhFfaCEICopBi4haWUiqqGgQW1OKaBpNIQEVvREi2lhaWCiC/4CSImgv2IgQELSSdKKlMUKEtTgr3jxuPI+9iQMD5+y9u/NjdmbO7IYYoywSQgvE2MqyXoyxudKKxKStHGvmhsoGl9dTGT2Xf/syweWFygiXHyoTXHegMsDVgprjLk5hS4wRenLD1fYUhjGans9jF/rRlwOuMhS2Yz924F0CO4EBjOTyXK0YwUVcwAcEHMJr9OaKudqLYBA/cQx7cT+NB1xrCld5cvLOGA7gqSIRricv7sED9Df1XB1PbcVOXMZnzOA7pvEcg3UTqjNY1QDlKmLSsRX+14NNlXamLlQyeDJBfenw+xmcxQ3cxunSCVYpINmYatUfHUlg3xaN9+MmjqR5uxPkaNltrZbChcFYUi8tmjuOqbIxt25pT7uifMThtvcBPMS84kvwKY2fizE+hhDCBkXGzuBZaUsN4qtPUVQj3uOJIhmGFSXlOO4loEmsr5KhtYIfvRjCUTxS1K8reKnIwAkLt/UHhqqUjUblIkFuxi18TRCv8KsNah5v8UbqRqqVi5JwOKhI/ym8wKzlg3+xzmGyrJ2QjC2U4ox4J72NS2fFEMI27CsdwEtlNsY43Wn9BVIlILNoo494t+CytD254bI2irngutJaN4Xr6mGkrpFVOb5VNbaqB96yRtfkiuBfxtf0UqUTxH9xDbU8XBaoPGAZt69dq3awy0uMLSH8fc4gvwFyuYuihNiCxwAAAABJRU5ErkJggg==');
INSERT INTO "tag" VALUES (1,'3D Cell Culture');
INSERT INTO "tag" VALUES (2,'Acid');
INSERT INTO "tag" VALUES (3,'Antibody');
INSERT INTO "tag" VALUES (4,'Anticancer Drug');
INSERT INTO "tag" VALUES (5,'Antigen');
INSERT INTO "tag" VALUES (6,'Apoptose Inhibitor');
INSERT INTO "tag" VALUES (7,'Base');
INSERT INTO "tag" VALUES (8,'Buffer');
INSERT INTO "tag" VALUES (9,'Cell Counting');
INSERT INTO "tag" VALUES (10,'Cell Culture');
INSERT INTO "tag" VALUES (11,'Cell Culture Medium');
INSERT INTO "tag" VALUES (12,'Cell Staining');
INSERT INTO "tag" VALUES (13,'Cell Seeding');
INSERT INTO "tag" VALUES (14,'Cloning');
INSERT INTO "tag" VALUES (15,'Coating');
INSERT INTO "tag" VALUES (16,'Cryopreservation');
INSERT INTO "tag" VALUES (17,'Cryostorage');
INSERT INTO "tag" VALUES (18,'Dissociation Enzyme');
INSERT INTO "tag" VALUES (19,'Electrophoresis');
INSERT INTO "tag" VALUES (20,'ELISA');
INSERT INTO "tag" VALUES (21,'Enzyme');
INSERT INTO "tag" VALUES (22,'Flow Cytometry');
INSERT INTO "tag" VALUES (23,'Fluorescence');
INSERT INTO "tag" VALUES (24,'Fluorescent Probe');
INSERT INTO "tag" VALUES (25,'Growth Factor');
INSERT INTO "tag" VALUES (26,'IgG');
INSERT INTO "tag" VALUES (27,'IgG1');
INSERT INTO "tag" VALUES (28,'IgG2');
INSERT INTO "tag" VALUES (29,'IgG2a');
INSERT INTO "tag" VALUES (30,'IgM');
INSERT INTO "tag" VALUES (31,'Immucytochemistry');
INSERT INTO "tag" VALUES (32,'Immunofluorescence');
INSERT INTO "tag" VALUES (33,'iPS (Induced Pluripotent Stem Cell)');
INSERT INTO "tag" VALUES (34,'Isotypic Control');
INSERT INTO "tag" VALUES (35,'Messenchymal Stem Cell');
INSERT INTO "tag" VALUES (36,'Microscopy');
INSERT INTO "tag" VALUES (37,'Molecular Biology');
INSERT INTO "tag" VALUES (38,'Monoclonal');
INSERT INTO "tag" VALUES (39,'Nuclear Staining');
INSERT INTO "tag" VALUES (40,'PARP Inhibitor');
INSERT INTO "tag" VALUES (41,'PCR');
INSERT INTO "tag" VALUES (42,'Polyclonal');
INSERT INTO "tag" VALUES (43,'Primary Antibody');
INSERT INTO "tag" VALUES (44,'Protein');
INSERT INTO "tag" VALUES (45,'Recombinant Antibody');
INSERT INTO "tag" VALUES (46,'Recombinant Protein');
INSERT INTO "tag" VALUES (47,'Secondary Antibody');
INSERT INTO "tag" VALUES (48,'Sequencing');
INSERT INTO "tag" VALUES (49,'Solvent');
INSERT INTO "tag" VALUES (50,'Small Molecule');
INSERT INTO "tag" VALUES (51,'Spheroid');
INSERT INTO "tag" VALUES (52,'Stem Cell');
INSERT INTO "tag" VALUES (53,'Viability Test');
INSERT INTO "tag" VALUES (54,'Western Blot');
INSERT INTO "unit" VALUES (1,'L',1,'quantity',NULL);
INSERT INTO "unit" VALUES (2,'mL',0.001,'quantity',1);
INSERT INTO "unit" VALUES (3,'µL',1.0e-06,'quantity',1);
INSERT INTO "unit" VALUES (4,'kg',1000,'quantity',5);
INSERT INTO "unit" VALUES (5,'g',1,'quantity',NULL);
INSERT INTO "unit" VALUES (6,'mg',0.001,'quantity',5);
INSERT INTO "unit" VALUES (7,'µg',1.0e-06,'quantity',5);
INSERT INTO "unit" VALUES (8,'m',1,'quantity',NULL);
INSERT INTO "unit" VALUES (9,'dm',10,'quantity',8);
INSERT INTO "unit" VALUES (10,'cm',100,'quantity',8);
INSERT INTO "unit" VALUES (11,'°K',1,'temperature',NULL);
INSERT INTO "unit" VALUES (12,'°F',1,'temperature',11);
INSERT INTO "unit" VALUES (13,'°C',1,'temperature',11);
INSERT INTO "unit" VALUES (14,'nM',1,'concentration',NULL);
INSERT INTO "unit" VALUES (15,'µM',1,'concentration',16);
INSERT INTO "unit" VALUES (16,'mM',1,'concentration',16);
INSERT INTO "unit" VALUES (17,'ng/L',1,'concentration',20);
INSERT INTO "unit" VALUES (18,'µg/L',1,'concentration',20);
INSERT INTO "unit" VALUES (19,'mg/L',1,'concentration',20);
INSERT INTO "unit" VALUES (20,'g/L',1,'concentration',NULL);
INSERT INTO "unit" VALUES (21,'%',1,'concentration',NULL);
INSERT INTO "unit" VALUES (22,'X',1,'concentration',NULL);
INSERT INTO "welcomeannounce" VALUES (1,'');
DROP INDEX IF EXISTS "idx_casnumber";
CREATE UNIQUE INDEX "idx_casnumber" ON "casnumber" (
	"casnumber_label"
);
DROP INDEX IF EXISTS "idx_category_label";
CREATE UNIQUE INDEX "idx_category_label" ON "category" (
	"category_label"
);
DROP INDEX IF EXISTS "idx_cenumber";
CREATE UNIQUE INDEX "idx_cenumber" ON "cenumber" (
	"cenumber_label"
);
DROP INDEX IF EXISTS "idx_classofcompound";
CREATE UNIQUE INDEX "idx_classofcompound" ON "classofcompound" (
	"classofcompound_label"
);
DROP INDEX IF EXISTS "idx_empiricalformula";
CREATE UNIQUE INDEX "idx_empiricalformula" ON "empiricalformula" (
	"empiricalformula_label"
);
DROP INDEX IF EXISTS "idx_entity";
CREATE UNIQUE INDEX "idx_entity" ON "entity" (
	"entity_name"
);
DROP INDEX IF EXISTS "idx_entityldapgroups";
CREATE UNIQUE INDEX "idx_entityldapgroups" ON "entityldapgroups" (
	"entityldapgroups_entity_id",
	"entityldapgroups_ldapgroup"
);
DROP INDEX IF EXISTS "idx_entitypeople";
CREATE UNIQUE INDEX "idx_entitypeople" ON "entitypeople" (
	"entitypeople_entity_id",
	"entitypeople_person_id"
);
DROP INDEX IF EXISTS "idx_hazardstatement";
CREATE UNIQUE INDEX "idx_hazardstatement" ON "hazardstatement" (
	"hazardstatement_reference"
);
DROP INDEX IF EXISTS "idx_linearformula";
CREATE UNIQUE INDEX "idx_linearformula" ON "linearformula" (
	"linearformula_label"
);
DROP INDEX IF EXISTS "idx_name";
CREATE UNIQUE INDEX "idx_name" ON "name" (
	"name_label"
);
DROP INDEX IF EXISTS "idx_permission";
CREATE UNIQUE INDEX "idx_permission" ON "permission" (
	"person",
	"permission_item_name",
	"permission_perm_name",
	"permission_entity_id"
);
DROP INDEX IF EXISTS "idx_permission_entity_id";
CREATE INDEX "idx_permission_entity_id" ON "permission" (
	"permission_entity_id"	ASC
);
DROP INDEX IF EXISTS "idx_permission_item_name";
CREATE INDEX "idx_permission_item_name" ON "permission" (
	"permission_item_name"	ASC
);
DROP INDEX IF EXISTS "idx_permission_perm_name";
CREATE INDEX "idx_permission_perm_name" ON "permission" (
	"permission_perm_name"	ASC
);
DROP INDEX IF EXISTS "idx_permission_person";
CREATE INDEX "idx_permission_person" ON "permission" (
	"person"	ASC
);
DROP INDEX IF EXISTS "idx_person";
CREATE UNIQUE INDEX "idx_person" ON "person" (
	"person_email"
);
DROP INDEX IF EXISTS "idx_personentities";
CREATE UNIQUE INDEX "idx_personentities" ON "personentities" (
	"personentities_person_id",
	"personentities_entity_id"
);
DROP INDEX IF EXISTS "idx_precautionarystatement";
CREATE UNIQUE INDEX "idx_precautionarystatement" ON "precautionarystatement" (
	"precautionarystatement_reference"
);
DROP INDEX IF EXISTS "idx_producer_label";
CREATE UNIQUE INDEX "idx_producer_label" ON "producer" (
	"producer_label"
);
DROP INDEX IF EXISTS "idx_producerref_label";
CREATE UNIQUE INDEX "idx_producerref_label" ON "producerref" (
	"producerref_label"
);
DROP INDEX IF EXISTS "idx_product_casnumber";
CREATE UNIQUE INDEX "idx_product_casnumber" ON "product" (
	"product_id",
	"casnumber"
);
DROP INDEX IF EXISTS "idx_product_cenumber";
CREATE UNIQUE INDEX "idx_product_cenumber" ON "product" (
	"product_id",
	"cenumber"
);
DROP INDEX IF EXISTS "idx_product_empiricalformula";
CREATE UNIQUE INDEX "idx_product_empiricalformula" ON "product" (
	"product_id",
	"empiricalformula"
);
DROP INDEX IF EXISTS "idx_product_name";
CREATE UNIQUE INDEX "idx_product_name" ON "product" (
	"product_id",
	"name"
);
DROP INDEX IF EXISTS "idx_productclassofcompound";
CREATE UNIQUE INDEX "idx_productclassofcompound" ON "productclassofcompound" (
	"productclassofcompound_product_id",
	"productclassofcompound_classofcompound_id"
);
DROP INDEX IF EXISTS "idx_producthazardstatements";
CREATE UNIQUE INDEX "idx_producthazardstatements" ON "producthazardstatements" (
	"producthazardstatements_product_id",
	"producthazardstatements_hazardstatement_id"
);
DROP INDEX IF EXISTS "idx_productprecautionarystatements";
CREATE UNIQUE INDEX "idx_productprecautionarystatements" ON "productprecautionarystatements" (
	"productprecautionarystatements_product_id",
	"productprecautionarystatements_precautionarystatement_id"
);
DROP INDEX IF EXISTS "idx_productsupplierrefs";
CREATE UNIQUE INDEX "idx_productsupplierrefs" ON "productsupplierrefs" (
	"productsupplierrefs_product_id",
	"productsupplierrefs_supplierref_id"
);
DROP INDEX IF EXISTS "idx_productsymbols";
CREATE UNIQUE INDEX "idx_productsymbols" ON "productsymbols" (
	"productsymbols_product_id",
	"productsymbols_symbol_id"
);
DROP INDEX IF EXISTS "idx_productsynonyms";
CREATE UNIQUE INDEX "idx_productsynonyms" ON "productsynonyms" (
	"productsynonyms_product_id",
	"productsynonyms_name_id"
);
DROP INDEX IF EXISTS "idx_producttags";
CREATE UNIQUE INDEX "idx_producttags" ON "producttags" (
	"producttags_product_id",
	"producttags_tag_id"
);
DROP INDEX IF EXISTS "idx_supplierref_label";
CREATE UNIQUE INDEX "idx_supplierref_label" ON "supplierref" (
	"supplierref_label"
);
DROP INDEX IF EXISTS "idx_tag_label";
CREATE UNIQUE INDEX "idx_tag_label" ON "tag" (
	"tag_label"
);
COMMIT;
