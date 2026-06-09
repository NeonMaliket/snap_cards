import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/features/quiz/components/quiz_answer.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/shared/decoration.dart';

class QuizCard extends StatelessWidget {
  const QuizCard({
    super.key,
    required this.question,
    required this.onAnswer,
    required this.questionIndex,
    required this.totalQuestions,
  });

  final int questionIndex;
  final int totalQuestions;
  final QuizQuestion question;
  final void Function(String answer) onAnswer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ),
      child: Column(
        mainAxisAlignment: .center,
        spacing: 25,
        children: [
          Container(
            decoration: decoration(Colors.teal),
            padding: .all(20),
            child: Column(
              children: [
                Text(
                  '${questionIndex + 1}/$totalQuestions',
                  style: GoogleFonts.fredoka(
                    fontSize: 25,
                    fontWeight: FontWeight.w500,
                    color: Colors.green,
                  ),
                ),
                Text(
                  question.question,
                  textAlign: .center,
                  style: GoogleFonts.fredoka(
                    fontSize: 25,
                    fontWeight: FontWeight.w500,
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
          ),

          Column(
            spacing: 10,
            children: [
              for (final (i, answer) in question.answers.indexed)
                QuizAnswer(
                  answer: answer,
                  index: i,
                  onAnswer: () => onAnswer(answer),
                  isCorrect: question.isCorrectAnswer(answer),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
