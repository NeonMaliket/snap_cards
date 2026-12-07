import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_history.dart';
import 'package:snap_cards/src/shared/shared.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

typedef QuizHistoryPageBeans = (QuizHistory,);

@ScreenRoute('/history')
class QuizHistoryPage extends SpringStatefulWidget<QuizHistoryPageBeans> {
  const QuizHistoryPage({super.key});

  @override
  State<QuizHistoryPage> createState() => _QuizHistoryPageState();
}

class _QuizHistoryPageState
    extends SpringState<QuizHistoryPage, QuizHistoryPageBeans> {
  late final Future<List<QuizModel>> _history;

  @override
  void initState() {
    super.initState();
    final (history,) = beans;
    _history = history.all();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<List<QuizModel>>(
                future: _history,
                builder: (context, snapshot) => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: 20,
                    children: [
                      NeonText(
                        'History',
                        style: theme.typography.displaySmall,
                        flicker: true,
                        neon: theme.tokens.neon.sign,
                      ),
                      for (final quiz in snapshot.data ?? const <QuizModel>[])
                        _HistoryItem(quiz),
                    ],
                  ),
                ),
              ),
            ),
            const MenuButton(),
          ],
        ),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem(this.quiz);

  final QuizModel quiz;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return SnapBox(
      style: theme.styles.historyItem,
      onPressed: () =>
          context.route.push(QuizReTakePageRoute.to(), extra: quiz),
      labels: [
        SnapLabel(quiz.title, style: theme.typography.bodyLarge),
        if (quiz.stats case final stats?)
          SnapLabel(
            stats.summary,
            style: theme.typography.bodyMedium,
            accent: true,
          ),
      ],
    );
  }
}
