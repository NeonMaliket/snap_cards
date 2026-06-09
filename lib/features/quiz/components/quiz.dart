import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:signals/signals_hooks.dart';
import 'package:snap_cards/features/quiz/components/quiz_card.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/model/quiz_report.dart';
import 'package:snap_cards/features/quiz/signals.dart';
import 'package:snap_cards/shared/decoration.dart';

class Quiz extends SignalStatefulWidget {
  const Quiz({super.key, required this.quizModel});

  final QuizModel quizModel;

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  late final Signal<QuizQuestion> currentQuestion;
  final remainingQuestions = signal(Queue<QuizQuestion>());
  final report = signal(Queue<QuizReport>());

  @override
  void initState() {
    super.initState();
    remainingQuestions.value = Queue()
      ..addAll(widget.quizModel.questions);
    currentQuestion = signal(remainingQuestions.value.first);
  }

  @override
  Widget build(BuildContext context) {
    final question = currentQuestion.value;
    return Column(
      children: [
        Padding(
          padding: const .all(20),
          child: Container(
            decoration: decoration(Colors.amber),
            padding: .all(20),
            child: Text(
              widget.quizModel.title,
              style: GoogleFonts.fredoka(
                fontSize: 20,
                fontWeight: FontWeight.w300,
                color: Colors.amber,
              ),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: Duration(milliseconds: 1300),
          switchInCurve: Curves.easeIn,
          switchOutCurve: Curves.fastOutSlowIn,
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              alignment: .topCenter,
              children: <Widget>[
                ...previousChildren,
                ?currentChild,
              ],
            );
          },
          child: QuizCard(
            key: ValueKey(question),
            question: question,
            onAnswer: (answer) => onAnswer(context, answer),
            questionIndex: widget.quizModel.questions.indexOf(
              currentQuestion.value,
            ),
            totalQuestions: widget.quizModel.questions.length,
          ),
        ),
      ],
    );
  }

  void onAnswer(BuildContext context, String answer) {
    final questions = Queue.of(remainingQuestions.value);
    final report = Queue.of(this.report.value);

    if (questions.isNotEmpty) {
      report.add(
        QuizReport(
          answer: answer,
          question: questions.removeFirst(),
        ),
      );
      this.report.value = report;

      if (questions.isNotEmpty) {
        currentQuestion.value = questions.first;
        remainingQuestions.value = questions;
      } else {
        quizReport.value = report;
        Navigator.pushNamed(context, '/quiz/result');
      }
    }
  }
}
