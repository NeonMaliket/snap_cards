import 'package:flutter/widgets.dart';
import 'package:snap_cards/features/dynamic_quiz/components/dynamic_quiz.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';

class DynamicQuizPage extends StatelessWidget {
  const DynamicQuizPage({
    super.key,
    required this.quizParams,
  });

  final QuizParams quizParams;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: DynamicQuiz(
          quizParams: quizParams,
        ),
      ),
    );
  }
}
