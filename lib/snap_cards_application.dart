import 'package:flutter/widgets.dart';
import 'package:snap_cards/features/error/error_page.dart';
import 'package:snap_cards/features/features.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/quiz_history_page.dart';
import 'package:snap_cards/features/quiz/quiz_re_take_page.dart';
import 'package:snap_cards/features/quiz/quiz_result_page.dart';
import 'package:snap_cards/features/quiz/signals.dart';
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
        '/error': (_) => ErrorPage(),
        '/quiz': (ctx) {
          final params =
              ModalRoute.of(ctx)?.settings.arguments as QuizParams?;
          if (params == null) {
            return const ErrorPage();
          }
          return QuizPage(
            quizParams: params,
          );
        },
        '/quiz/result': (_) => QuizResultPage(),
        '/quiz/re_take': (ctx) {
          final quiz =
              ModalRoute.of(ctx)?.settings.arguments as QuizModel?;
          if (quiz == null) {
            return const ErrorPage();
          }
          return QuizReTakePage(quiz: quiz);
        },
        '/quiz/history': (_) => QuizHistoryPage(
          history: quizHistory.value,
        ),
      },
      pageRouteBuilder:
          <T>(RouteSettings settings, WidgetBuilder builder) {
            return PageRouteBuilder<T>(
              settings: settings,
              transitionDuration: Duration(milliseconds: 500),
              reverseTransitionDuration: Duration(milliseconds: 500),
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
                  ) {
                    if (secondaryAnimation.status !=
                        AnimationStatus.dismissed) {
                      return FadeTransition(
                        opacity: Tween<double>(
                          begin: 1.0,
                          end: 0.0,
                        ).animate(secondaryAnimation),
                        child: child,
                      );
                    }

                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
            );
          },
    );
  }
}
