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
    required this.quesionIndex,
  });

  final int quesionIndex;
  final QuizQuestion question;
  final Function(bool success) onAnswer;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        child: Column(
          mainAxisAlignment: .center,
          spacing: 100,
          children: [
            Container(
              decoration: decoration(Colors.teal),
              padding: .all(20),
              child: Column(
                children: [
                  Text(
                    '${quesionIndex + 1}/10',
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
                for (String answer in question.answers)
                  QuizAnswer(
                    answer: answer,
                    index: question.answers.indexOf(answer),
                    onAnswer: () {
                      onAnswer(question.isCorrectAnswer(answer));
                    },
                    isCorrect: question.isCorrectAnswer(answer),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
