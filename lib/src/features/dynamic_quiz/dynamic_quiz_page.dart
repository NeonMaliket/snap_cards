import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/dynamic_quiz/components/dynamic_quiz.dart';
import 'package:snap_cards/src/features/error/error_page.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

@ScreenRoute('/quiz', params: {'file': String, 'type': String})
class DynamicQuizPage extends StatelessWidget {
  const DynamicQuizPage({super.key});

  @override
  Widget build(BuildContext context) {
    final path = context.route.get(DynamicQuizPageRoute.file);
    if (path == null) {
      return const ErrorPage();
    }
    final image = context.route.get(DynamicQuizPageRoute.type) == 'image';
    return SafeArea(
      child: Center(
        child: DynamicQuiz(key: ValueKey(path), path: path, image: image),
      ),
    );
  }
}
