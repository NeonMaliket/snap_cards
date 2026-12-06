import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_report.dart';
import 'package:snap_cards/src/features/quiz/quiz_session.dart';
import 'package:snap_cards/src/shared/shared.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

@ScreenRoute('/result')
class QuizResultPage extends SpringStatelessWidget<(QuizSession,)> {
  const QuizResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final (session,) = beans;
    final theme = context.theme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 20,
        children: [
          Text(
            'Quiz Result',
            textAlign: .center,
            style: theme.typography.displaySmall,
          ),
          if (session.stats case final stats?)
            Text(
              stats.summary,
              textAlign: .center,
              style: theme.typography.bodyMedium,
            ),
          for (final report in session.report) _ReportItem(report),
          const MenuButton(),
          SnapBox.button(
            'Re-take',
            height: 50,
            style: theme.styles.goButton,
            onPressed: () {
              final lastQuiz = session.lastQuiz;
              if (lastQuiz != null) {
                context.route.push(QuizReTakePageRoute.to(), extra: lastQuiz);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ReportItem extends StatelessWidget {
  const _ReportItem(this.report);

  final QuizReport report;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return SnapBox(
      style: report.isCorrect
          ? theme.styles.resultCorrect
          : theme.styles.resultWrong,
      labels: [
        SnapLabel(
          report.question.question,
          style: theme.typography.bodyMedium,
          accent: true,
        ),
        SnapLabel(report.answer, style: theme.typography.bodyMedium),
      ],
    );
  }
}
