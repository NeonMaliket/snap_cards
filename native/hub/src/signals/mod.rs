use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

#[derive(Deserialize, DartSignal)]
pub struct ParsePdfSignal {
    pub file_path: String,
}

#[derive(Serialize, RustSignal)]
pub struct PdfContentSignal {
    pub content: String,
}
