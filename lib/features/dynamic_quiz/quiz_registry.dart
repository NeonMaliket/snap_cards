import 'dart:collection';

import 'package:signals/signals.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/model/quiz_report.dart';
import 'package:uuid/v4.dart';

class DynamicQuizRegistry {
  final Map<int, QuizQuestion> questions = {};
  final Map<String, int> answerOwner = {};
  final MapSignal<int, String> selection = mapSignal({});

  String title = '';

  bool get isComplete =>
      questions.isNotEmpty && selection.length >= questions.length;

  List<QuizQuestion> get orderedQuestions =>
      _sorted.map((entry) => entry.value).toList();

  Queue<QuizReport> report() => Queue.of(
    _sorted
        .where((entry) => selection[entry.key] != null)
        .map(
          (entry) => QuizReport(
            question: entry.value,
            answer: selection[entry.key]!,
          ),
        ),
  );

  List<MapEntry<int, QuizQuestion>> get _sorted =>
      questions.entries.toList()..sort(
        (a, b) => a.key.compareTo(b.key),
      );

  void registerQuestion({
    required int questionIndex,
    required QuizQuestion question,
    required List<String> answerComponentIds,
  }) {
    questions[questionIndex] = question;
    for (final id in answerComponentIds) {
      answerOwner[id] = questionIndex;
    }
  }

  QuizModel asModel() {
    return QuizModel(
      id: UuidV4().generate(),
      title: title,
      questions: orderedQuestions,
    );
  }

  void dispose() {
    selection.dispose();
  }
}
