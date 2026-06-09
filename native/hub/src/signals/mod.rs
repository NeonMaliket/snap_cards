use crate::entity::QuizModelEntity;
use rinf::{DartSignal, RustSignal};
use serde::{Deserialize, Serialize};

#[derive(Deserialize, DartSignal)]
pub struct AppInitSignal {
    pub root: String,
}

#[derive(Deserialize, DartSignal)]
pub struct ParsePdfSignal {
    pub file_path: String,
}

#[derive(Serialize, RustSignal)]
pub struct PdfContentSignal {
    pub content: String,
}

#[derive(Deserialize, DartSignal, Debug)]
pub struct StoreQuizSignal {
    pub quiz: QuizModelEntity,
}

#[derive(Deserialize, DartSignal)]
pub struct LoadQuizHistoryRequestSignal;

#[derive(Serialize, RustSignal, Debug)]
pub struct LoadQuizHistorySignal {
    pub history: Vec<QuizModelEntity>,
}
