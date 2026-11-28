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
        QuizTitle(title: widget.quizModel.title),
        QuizBody(
          quizModel: widget.quizModel,
          question: question,
          onAnswer: onAnswer,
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
        Navigator.pushReplacementNamed(context, '/quiz/result');
      }
    }
  }
}

class QuizTitle extends StatelessWidget {
  const QuizTitle({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .all(20),
      child: Container(
        decoration: decoration(Colors.amber),
        padding: .all(20),
        child: Text(
          title,
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w300,
            color: Colors.amber,
          ),
        ),
      ),
    );
  }
}

class QuizBody extends StatelessWidget {
  const QuizBody({
    super.key,
    required this.quizModel,
    required this.question,
    required this.onAnswer,
  });

  final QuizModel quizModel;
  final QuizQuestion question;
  final Function(BuildContext context, String answer) onAnswer;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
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
        questionIndex: quizModel.questions.indexOf(
          question,
        ),
        totalQuestions: quizModel.questions.length,
      ),
    );
  }
}
