mod entity;
mod handlers;
mod signals;

use rinf::{DartSignal, debug_print, write_interface};
use rinf_router::Router;
use sqlx::SqlitePool;
use sqlx::sqlite::{SqliteConnectOptions, SqliteJournalMode, SqlitePoolOptions};

use self::handlers::{
    handle_load_quiz_history_signal, handle_parse_pdf_signal, handle_store_quiz_signal,
};

write_interface!();

#[derive(Clone)]
pub struct AppState {
    pub(crate) pool: SqlitePool,
}

#[tokio::main(flavor = "current_thread")]
async fn main() {
    let db_path = match signals::AppInitSignal::get_dart_signal_receiver()
        .recv()
        .await
    {
        Some(s) => {
            let path = format!("{}/snap_cards.db", s.message.root);
            debug_print!("DB path: {}", path);
            path
        }
        None => return,
    };

    let options = SqliteConnectOptions::new()
        .filename(&db_path)
        .create_if_missing(true)
        .journal_mode(SqliteJournalMode::Wal);

    let pool = match SqlitePoolOptions::new()
        .max_connections(1)
        .connect_with(options)
        .await
    {
        Ok(pool) => pool,
        Err(err) => {
            debug_print!("Database initialization failed: {:?}", err);
            return;
        }
    };

    if let Err(err) = sqlx::migrate!().run(&pool).await {
        debug_print!("Migration failed: {:?}", err);
        return;
    }

    Router::new()
        .route(handle_parse_pdf_signal)
        .route(handle_store_quiz_signal)
        .route(handle_load_quiz_history_signal)
        .with_state(AppState { pool })
        .run()
        .await;
}
