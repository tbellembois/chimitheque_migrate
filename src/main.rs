//! `chimitheque_migrate <previous version database> <new database>`: migrates
//! the database of the previous version of Chimithèque into a new database.
//! The invalid values are logged, with what happens to them: see the policy
//! in `clean`. Set `RUST_LOG` (default `info`) to choose the log level.

use chimitheque_migrate::migrate;
use log::error;
use std::process::ExitCode;

fn main() -> ExitCode {
    env_logger::Builder::from_env(env_logger::Env::default().default_filter_or("info")).init();

    let args: Vec<String> = std::env::args().collect();
    let [_, old_db_path, new_db_path] = args.as_slice() else {
        eprintln!("usage: chimitheque_migrate <previous version database> <new database>");
        return ExitCode::FAILURE;
    };

    match migrate(old_db_path, new_db_path) {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => {
            error!("{err}");
            ExitCode::FAILURE
        }
    }
}
