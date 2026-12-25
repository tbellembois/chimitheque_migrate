Migrates a database of the previous version of [Chimithèque](https://github.com/tbellembois/chimitheque_back) (Go) into a new database, and cleans its values with the rules of [chimitheque_types](https://github.com/tbellembois/chimitheque_types), as the backend would save them.

## Usage

```sh
chimitheque_migrate storage.db new.db
```

The previous version is opened read-only. The new database must not exist. Set `RUST_LOG` (default `info`) to choose the log level.

The migration runs in one transaction, and checks the migrated data as the backend would: the values with the rules of `chimitheque_types`, the rules across rows (`RULES` in `src/rules.rs`) and the foreign keys. If the migration fails, or a check fails, nothing is written: the problems are listed, and the new database is removed.

## Invalid values

Every change is logged, with the table and the id of the row:

- an invalid optional value is dropped (NULL), as error: a number out of range (with its unit), a date before the entry date, invalid CMR codes, an invalid color;
- an invalid label (a CAS or CE number, a hazard or precautionary statement, a name, a formula...) is not copied, as error: the rows that refer to it lose it;
- rows identical once cleaned are merged into the one with the lowest id, as info, and the rows that refer to them follow: e.g. the tags `solvent` and ` solvent `, the empirical formulas `OC3H6` and `C3H6O`;
- an entity name of another row gets the id of its row as suffix (`B_4`), an email of another row as plus address (`user+8@x`), as error;
- an empty entity or store location name gets its id as name, a product whose name is not copied the name `UNNAMED <id>`, as error;
- a biological product or a consumable without producer reference, or whose reference is not copied, gets the `unknown` reference of the `unknown` producer, as error;
- an invalid email stops the migration before it starts: the invalid emails are listed, to fix in the previous version.

## Code

- `src/migration.sql`: the conversion, set-based: the maps of the merged rows, the units, the permissions, the store locations tree, the storage history.
- `src/clean.rs`: the SQL functions of the values called by `migration.sql`, wrapping `chimitheque_types`.
- `src/check.rs`: the read-only check of the migrated values.
- `src/rules.rs`: the rules of the data across rows, as queries, enforced by the `chimitheque_back` handlers.
- `src/resources/shema-old.sql`: the schema and base data of the previous version, for the tests.
- `src/resources/migration_check.sql`: counts the rows of each table, to compare both databases after a migration. The `permission` counts differ, because of the conversion.
