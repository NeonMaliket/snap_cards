mod db;
mod entity;
mod handlers;
mod signals;

use rinf::{debug_print, write_interface};
use rinf_router::Router;
use sqlx::SqlitePool;

use self::db::init_db;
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
    let pool = match init_db().await {
        Ok(pool) => pool,
        Err(err) => {
            debug_print!("Database initialization error: {:?}", err);
            return;
        }
    };

    Router::new()
        .route(handle_parse_pdf_signal)
        .route(handle_store_quiz_signal)
        .route(handle_load_quiz_history_signal)
        .with_state(AppState { pool })
        .run()
        .await;
}
