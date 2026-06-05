import 'package:flutter/material.dart';
import 'package:snap_cards/features/quiz/components/quiz.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';

class QuizReTakePage extends StatelessWidget {
  const QuizReTakePage({super.key, required this.quiz});

  final QuizModel quiz;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Quiz(
        quizModel: quiz,
      ),
    );
  }
}
