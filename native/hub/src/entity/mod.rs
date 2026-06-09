use rinf::SignalPiece;
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize, SignalPiece, Debug)]
pub struct QuizQuestionEntity {
    pub question: String,
    pub answers: Vec<String>,
    pub correct_answer_index: u8,
}

#[derive(Serialize, Deserialize, SignalPiece, Debug)]
pub struct QuizModelEntity {
    pub id: String,
    pub title: String,
    pub questions: Vec<QuizQuestionEntity>,
}
