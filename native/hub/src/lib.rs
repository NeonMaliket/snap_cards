mod handlers;
mod signals;

use rinf::{dart_shutdown, write_interface};
use tokio::spawn;

use self::handlers::handle_parse_pdf_signal;

write_interface!();

#[tokio::main(flavor = "current_thread")]
async fn main() {
    spawn(handle_parse_pdf_signal());
    dart_shutdown().await;
}
