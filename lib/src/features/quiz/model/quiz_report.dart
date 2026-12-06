import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';

class QuizReport {
  final QuizQuestion question;
  final String answer;

  QuizReport({required this.question, required this.answer});

  bool get isCorrect => question.isCorrectAnswer(answer);
}
