import 'package:flutter/widgets.dart';
import 'package:snap_cards/features/features.dart';
import 'package:snap_cards/features/quiz/quiz_result.dart';
import 'package:snap_cards/shared/shared.dart';

class SnapCardsApplication extends StatelessWidget {
  const SnapCardsApplication({super.key});
  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Snap Cards',
      color: const Color(0xFF123456),
      textStyle: const TextStyle(color: Color(0xFFFFFFFF)),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (_) => ExplorerPage(),
        '/quiz': (_) => QuizPage(),
        '/quiz_result': (_) => QuizResult(),
      },
      pageRouteBuilder:
          <T>(RouteSettings settings, WidgetBuilder builder) {
            return PageRouteBuilder<T>(
              settings: settings,
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder:
                  (
                    context,
                    animation,
                    secondaryAnimation,
                  ) => Background(child: builder(context)),
              transitionsBuilder:
                  (
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ) => child,
            );
          },
    );
  }
}
