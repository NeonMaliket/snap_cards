import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:signals/signals_hooks.dart';
import 'package:snap_cards/features/quiz/components/quiz_card.dart';
import 'package:snap_cards/features/quiz/components/signals.dart';
import 'package:snap_cards/features/quiz/model/history_log.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';

class Quiz extends SignalStatefulWidget {
  const Quiz({super.key, required this.quizModel});

  final QuizModel quizModel;

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  late final Signal<QuizQuestion> currentQuestion;
  final remainingQuestions = signal(Queue<QuizQuestion>());
  final history = signal(Queue<HistoryLog>());

  @override
  void initState() {
    super.initState();
    remainingQuestions.value = Queue()
      ..addAll(widget.quizModel.quesions);
    currentQuestion = signal(remainingQuestions.value.first);
  }

  @override
  Widget build(BuildContext context) {
    final question = currentQuestion.value;
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 1300),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.fastOutSlowIn,
      child: QuizCard(
        key: ValueKey(question),
        question: question,
        onAnswer: (answer) => onAnswer(context, answer),
        quesionIndex: widget.quizModel.quesions.indexOf(
          currentQuestion.value,
        ),
      ),
    );
  }

  void onAnswer(BuildContext context, String answer) {
    final questions = Queue.of(remainingQuestions.value);
    final history = Queue.of(this.history.value);

    if (questions.isNotEmpty) {
      history.add(
        HistoryLog(
          answer: answer,
          question: questions.removeFirst(),
        ),
      );
      this.history.value = history;

      if (questions.isNotEmpty) {
        currentQuestion.value = questions.first;
        remainingQuestions.value = questions;
      } else {
        historyLogs.value = history;
        Navigator.pushNamed(context, '/quiz_result');
      }
    }
  }
}
