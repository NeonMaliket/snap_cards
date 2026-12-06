import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/dynamic_quiz/components/dynamic_quiz.dart';
import 'package:snap_cards/src/features/error/error_page.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

@ScreenRoute('/retake', extra: QuizModel)
class QuizReTakePage extends StatelessWidget {
  const QuizReTakePage({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.route.get(QuizReTakePageRoute.extra);
    if (quiz == null) {
      return const ErrorPage();
    }
    return SafeArea(
      child: Center(
        child: DynamicQuiz.retake(key: ObjectKey(quiz), retake: quiz),
      ),
    );
  }
}
