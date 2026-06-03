import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:signals/signals_hooks.dart';
import 'package:snap_cards/features/quiz/components/quiz_card.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';

class Quiz extends SignalStatefulWidget {
  const Quiz({super.key, required this.quizModel});

  final QuizModel quizModel;

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  late final Signal<QuizQuestion> currentQuestion;
  final opacity = signal(1.0);
  final remainingQuestions = signal(Queue<QuizQuestion>());
  final answeredQuestions = signal(Queue<(String, QuizQuestion)>());

  @override
  void initState() {
    super.initState();
    remainingQuestions.value = Queue()
      ..addAll(widget.quizModel.quesions);
    currentQuestion = signal(remainingQuestions.value.first);

    effect(() {
      final remaining = remainingQuestions.value;
      opacity.value = 0.0;
      Future.delayed(Duration(milliseconds: 400)).then((_) {
        if (remaining.isNotEmpty) {
          currentQuestion.value = remaining.first;
        }
        opacity.value = 1.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = currentQuestion.value;
    return AnimatedOpacity(
      opacity: opacity.value,
      duration: Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      child: QuizCard(
        question: question,
        onAnswer: (String answer) {
          final questions = Queue.of(remainingQuestions.value);
          final answered = Queue.of(answeredQuestions.value);

          if (questions.isNotEmpty) {
            answered.add((answer, questions.removeFirst()));

            remainingQuestions.value = questions;
            answeredQuestions.value = answered;
          } else {
            debugPrint('RESULT: $answered');
          }
        },
        quesionIndex: widget.quizModel.quesions.indexOf(
          currentQuestion.value,
        ),
      ),
    );
  }
}
