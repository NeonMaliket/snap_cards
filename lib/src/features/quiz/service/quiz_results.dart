import 'dart:async';

import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_report.dart';
import 'package:snap_cards/src/features/quiz/quiz_session.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_history.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Service()
class QuizResults {
  QuizResults(this._session, this._history, this._ids);

  final QuizSession _session;
  final QuizHistory _history;
  final IdGenerator _ids;

  void save(String title, List<QuizReport> report, {QuizStats? stats}) {
    final quiz = QuizModel(
      id: _ids.generateId(),
      title: title,
      questions: [for (final answered in report) answered.question],
      stats: stats,
    );
    _session
      ..lastQuiz = quiz
      ..report = report
      ..stats = stats;
    if (stats != null) {
      unawaited(_history.save(quiz));
    }
  }
}
