import 'package:snap_cards/features/quiz/model/quiz_model.dart';

class HistoryLog {
  final QuizQuestion question;
  final String answer;

  HistoryLog({required this.question, required this.answer});

  bool get isCorrect => question.isCorrectAnswer(answer);
}
