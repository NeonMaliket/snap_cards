import 'dart:math' show Random;

import 'package:snap_cards/src/features/dynamic_quiz/components/quiz_components.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_card_mapping.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_report.dart';
import 'package:spring_boot_starter_flutter_signals/spring_boot_starter_flutter_signals.dart';

@Component()
class QuizSelections {
  QuizComponent? quiz;

  @Signal()
  Map<String, String> answers = {};

  final Map<String, List<int>> _orders = {};
  final Random _random = Random();

  void clear() {
    quiz = null;
    answers = {};
    _orders.clear();
  }

  List<int> orderOf(QuizCardComponent card) => _orders.putIfAbsent(
    card.question,
    () => List.generate(card.answers.length, (i) => i)..shuffle(_random),
  );

  int numberOf(QuizCardComponent card, QuizAnswerComponent answer) =>
      orderOf(card).indexOf(
        card.answers.indexWhere((a) => a.answer == answer.answer),
      ) +
      1;

  void pick(QuizCardComponent card, String answer) =>
      answers = {...answers, card.question: answer};

  bool isPicked(QuizCardComponent card, String answer) =>
      answers[card.question] == answer;

  bool get isComplete => switch (quiz) {
    final quiz? => quiz.cards.every((c) => answers.containsKey(c.question)),
    null => false,
  };

  List<QuizReport> get report => [
    for (final card in quiz?.cards ?? const <QuizCardComponent>[])
      if (answers[card.question] case final answer?)
        QuizReport(question: card.toQuestion(), answer: answer),
  ];
}
