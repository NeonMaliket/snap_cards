import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/shared/shared.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart'
    show
        ChatModel,
        LocalChatModel,
        ModelPreparing,
        ModelReadiness,
        ModelUnavailable,
        ThemeLoader;

class ModelStatus extends StatelessWidget {
  const ModelStatus(this.model, {super.key});

  final ChatModel model;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final local = model is LocalChatModel ? model as LocalChatModel : null;
    return StreamBuilder<ModelReadiness>(
      key: ObjectKey(model),
      stream: local?.readinessChanges,
      initialData: local?.readiness,
      builder: (context, snapshot) => SizedBox(
        height: 60,
        child: switch (snapshot.data) {
          ModelUnavailable(:final reason) => NeonText(
            reason,
            style: theme.typography.bodyMedium,
            neon: theme.tokens.message.failure,
          ),
          ModelPreparing(:final progress) => Column(
            spacing: 8,
            children: [
              ThemeLoader(theme.loaders.quiz, size: const Size(200, 36)),
              if (progress != null)
                NeonText(
                  'Loading ${(progress * 100).round()}%',
                  style: theme.typography.bodyMedium,
                  neon: theme.tokens.neon.info,
                ),
            ],
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}
