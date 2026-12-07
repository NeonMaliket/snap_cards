import 'dart:async';

import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_report.dart';
import 'package:snap_cards/src/features/quiz/quiz_session.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_history.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

final class QuizSaved {
  const QuizSaved(this.quiz);

  final QuizModel quiz;
}

@Service()
class QuizResults {
  QuizResults(this._session, this._history, this._ids, this._events);

  final QuizSession _session;
  final QuizHistory _history;
  final IdGenerator _ids;
  final ApplicationEventPublisher _events;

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
      unawaited(
        _history.save(quiz).then((_) => _events.publishEvent(QuizSaved(quiz))),
      );
    }
  }
}
