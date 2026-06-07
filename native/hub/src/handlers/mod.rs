use rinf::{DartSignal, RustSignal, debug_print};

use crate::signals::{ParsePdfSignal, PdfContentSignal};

pub async fn handle_parse_pdf_signal() {
    let receiver = ParsePdfSignal::get_dart_signal_receiver();
    while let Some(signal) = receiver.recv().await {
        let path = signal.message.file_path;
        debug_print!("FROM RUST PART U KNOW?: {:?}", path);

        match std::fs::read(path) {
            Ok(bytes) => {
                debug_print!("File found");
                match pdf_extract::extract_text_from_mem(&bytes) {
                    Ok(extracted_lines) => {
                        let lines = extracted_lines.lines();
                        debug_print!("PDF parsed");
                        debug_print!("Lines: {:?}", lines.clone().count());
                        PdfContentSignal {
                            content: lines.collect(),
                        }
                        .send_signal_to_dart();
                    }
                    Err(err) => debug_print!("PDF parsing error: {:?}", err),
                }
            }
            Err(err) => {
                debug_print!("File error: {:?}", err);
            }
        }
    }
}
