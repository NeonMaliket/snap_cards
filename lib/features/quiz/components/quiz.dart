import 'package:flutter/widgets.dart';
import 'package:snap_cards/features/quiz/components/quiz_card.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';

class Quiz extends StatelessWidget {
  const Quiz({super.key, required this.quizModel});

  final QuizModel quizModel;

  @override
  Widget build(BuildContext context) {
    final firstQuestion = quizModel.quesions.first;
    return QuizCard(
      question: firstQuestion,
      onAnswer: (bool success) {
        print("IS CORRECT: $success");
      },
      quesionIndex: quizModel.quesions.indexOf(firstQuestion),
    );
  }
}
