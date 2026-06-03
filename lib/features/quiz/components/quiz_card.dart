import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/features/quiz/components/quiz_answer.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/shared/decoration.dart';

class QuizCard extends StatelessWidget {
  const QuizCard({super.key, required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisAlignment: .center,
        spacing: 100,
        children: [
          Container(
            decoration: decoration(Colors.teal),
            padding: .all(20),
            child: Text(
              question.question,
              textAlign: .center,
              style: GoogleFonts.fredoka(
                fontSize: 25,
                fontWeight: FontWeight.w500,
                color: Colors.amber,
              ),
            ),
          ),

          Column(
            spacing: 10,
            children: [
              for (String answer in question.answers)
                QuizAnswer(
                  answer: answer,
                  index: question.answers.indexOf(answer),
                  onClick: () {
                    print(answer);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
