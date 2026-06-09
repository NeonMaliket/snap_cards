use rinf::{RustSignal, debug_print};
use rinf_router::State;

use sqlx::Row;

use crate::AppState;
use crate::entity::{QuizModelEntity, QuizQuestionEntity};
use crate::signals::{
    LoadQuizHistoryRequestSignal, LoadQuizHistorySignal, ParsePdfSignal, PdfContentSignal,
    StoreQuizSignal,
};

pub async fn handle_parse_pdf_signal(State(_): State<AppState>, signal: ParsePdfSignal) {
    let path = signal.file_path;
    match std::fs::read(path) {
        Ok(bytes) => match pdf_extract::extract_text_from_mem(&bytes) {
            Ok(extracted_lines) => {
                let lines = extracted_lines.lines();
                PdfContentSignal {
                    content: lines.collect(),
                }
                .send_signal_to_dart();
            }
            Err(err) => debug_print!("PDF parsing error: {:?}", err),
        },
        Err(err) => {
            debug_print!("File error: {:?}", err);
        }
    }
}

pub async fn handle_store_quiz_signal(State(state): State<AppState>, signal: StoreQuizSignal) {
    let Ok(questions_json) = serde_json::to_string(&signal.quiz.questions) else {
        return;
    };
    let result =
        sqlx::query("INSERT OR REPLACE INTO quizzes (id, title, questions) VALUES (?, ?, ?)")
            .bind(&signal.quiz.id)
            .bind(&signal.quiz.title)
            .bind(&questions_json)
            .execute(&state.pool)
            .await;

    if let Err(err) = result {
        debug_print!("Failed to store quiz: {:?}", err);
    }

    handle_load_quiz_history_signal(State(state), LoadQuizHistoryRequestSignal).await;
}

pub async fn handle_load_quiz_history_signal(
    State(state): State<AppState>,
    _signal: LoadQuizHistoryRequestSignal,
) {
    let result_set = sqlx::query("SELECT id, title, questions FROM quizzes")
        .fetch_all(&state.pool)
        .await;
    match result_set {
        Ok(rows) => {
            let history = rows
                .into_iter()
                .filter_map(|row| {
                    let questions: Vec<QuizQuestionEntity> =
                        serde_json::from_str(row.get("questions")).ok()?;
                    Some(QuizModelEntity {
                        id: row.get("id"),
                        title: row.get("title"),
                        questions,
                    })
                })
                .collect();

            LoadQuizHistorySignal { history }.send_signal_to_dart();
        }
        Err(err) => debug_print!("Failed to load quiz history: {:?}", err),
    }
}
