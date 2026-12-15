import 'dart:math' show max;

import 'package:snap_cards/src/features/dynamic_quiz/components/quiz_components.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';

extension QuizModelComponent on QuizModel {
  QuizComponent toComponent() => QuizComponent(
    title: title,
    cards: [for (final question in questions) question.toCard()],
  );
}

extension QuizQuestionCard on QuizQuestion {
  QuizCardComponent toCard() => QuizCardComponent(
    question: question,
    answers: [
      for (final (index, answer) in answers.indexed)
        QuizAnswerComponent(
          answer: answer,
          isCorrect: index == correctAnswerIndex,
        ),
    ],
  );
}

extension QuizCardQuestion on QuizCardComponent {
  QuizQuestion toQuestion() => QuizQuestion(
    question: question,
    answers: [for (final option in answers) option.answer],
    correctAnswerIndex: max(answers.indexWhere((a) => a.isCorrect), 0),
  );
}
