use rinf::{DartSignal, debug_print};
use sqlx::sqlite::{SqliteConnectOptions, SqliteJournalMode, SqlitePoolOptions};
use sqlx::{Error, Pool, Sqlite};

use crate::signals;

pub(crate) async fn init_db() -> Result<Pool<Sqlite>, Error> {
    let db_path = match signals::AppInitSignal::get_dart_signal_receiver()
        .recv()
        .await
    {
        Some(s) => {
            let path = format!("{}/snap_cards.db", s.message.root);
            debug_print!("DB path: {}", path);
            path
        }
        None => {
            return Err(Error::Protocol("AppInit signal channel closed".into()));
        }
    };

    let options = SqliteConnectOptions::new()
        .filename(&db_path)
        .create_if_missing(true)
        .journal_mode(SqliteJournalMode::Wal);

    let pool = SqlitePoolOptions::new()
        .max_connections(1)
        .connect_with(options)
        .await?;

    sqlx::migrate!().run(&pool).await?;

    Ok(pool)
}
