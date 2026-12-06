import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/shared/shared.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart'
    show ThemeLoader;

class QuizLoading extends StatelessWidget {
  const QuizLoading({super.key, this.text = 'Creating your quiz…'});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      mainAxisAlignment: .center,
      spacing: 24,
      children: [
        ThemeLoader(theme.loaders.quiz),
        Text(text, textAlign: .center, style: theme.typography.headlineSmall),
      ],
    );
  }
}

class QuizFailure extends StatelessWidget {
  const QuizFailure({super.key, required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      mainAxisAlignment: .center,
      spacing: 24,
      children: [
        Text(
          text,
          textAlign: .center,
          style: theme.typography.headlineSmall.copyWith(
            color: theme.tokens.message.warning,
          ),
        ),
        SnapBox.button(
          'Try again',
          width: 200,
          height: 50,
          style: theme.styles.goButton,
          onPressed: onRetry,
        ),
        const MenuButton(),
      ],
    );
  }
}
