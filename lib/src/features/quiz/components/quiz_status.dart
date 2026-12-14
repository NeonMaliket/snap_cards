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
    final wide = MediaQuery.orientationOf(context) == .landscape;
    return Column(
      mainAxisAlignment: .end,
      spacing: wide ? 6 : 24,
      children: [
        ThemeLoader(theme.loaders.quiz, size: Size(280, wide ? 52 : 80)),
        NeonText(
          text,
          style: theme.typography.headlineSmall,
          neon: theme.tokens.neon.sign,
          flicker: true,
        ),
        SizedBox(height: wide ? 16 : 120),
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
    return Padding(
      padding: const .symmetric(horizontal: 20),
      child: Column(
        spacing: 24,
        children: [
          const Spacer(),
          NeonText(
            text,
            style: theme.typography.headlineSmall,
            neon: theme.tokens.message.warning,
            flicker: true,
          ),
          SnapBox.button(
            'Try again',
            width: double.infinity,
            height: 50,
            style: theme.styles.goButton,
            onPressed: onRetry,
          ),
          const Spacer(),
          const MenuButton(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
