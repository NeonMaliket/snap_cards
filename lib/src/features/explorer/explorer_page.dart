import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/ai/components/model_status.dart';
import 'package:snap_cards/src/features/ai/model_choice.dart';
import 'package:snap_cards/src/shared/shared.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart'
    show ChatModel;
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';
import 'package:spring_boot_starter_flutter_signals/spring_boot_starter_flutter_signals.dart'
    show Watch;

@ScreenRoute('/', title: 'Snap Cards')
class ExplorerPage extends StatelessWidget {
  const ExplorerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final choice = context.bean<ModelChoice>();
    return Watch((context) {
      final theme = context.theme;
      final model = choice.selected;
      return SafeArea(
        child: Column(
          spacing: 20,
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: .scaleDown,
                  child: Column(
                    mainAxisSize: .min,
                    spacing: 20,
                    children: [
                      NeonText(
                        'Upload content for splitting',
                        style: theme.typography.headlineSmall,
                        flicker: true,
                        neon: theme.tokens.neon.sign,
                      ),
                      Column(
                        spacing: 5,
                        children: [
                          Row(
                            spacing: 5,
                            mainAxisAlignment: .center,
                            children: [
                              SnapBox.button(
                                'PDF',
                                style: theme.styles.pdfButton,
                                onPressed: () =>
                                    _pick(context, model, FileType.custom),
                              ),
                              SnapBox.button(
                                'Photo',
                                style: theme.styles.photoButton,
                                onPressed: ModelChoice.seesImages(model)
                                    ? () =>
                                          _pick(context, model, FileType.image)
                                    : null,
                              ),
                            ],
                          ),
                          SnapBox.button(
                            'History',
                            style: theme.styles.historyButton,
                            width: 305,
                            height: 75,
                            onPressed: () =>
                                context.route.push(QuizHistoryPageRoute.to()),
                          ),
                          Row(
                            spacing: 5,
                            mainAxisAlignment: .center,
                            children: [
                              for (final option in choice.models)
                                SnapBox.button(
                                  ModelChoice.nameOf(option),
                                  width: 98,
                                  height: 50,
                                  style: theme.styles.modelOption,
                                  selected: identical(option, model),
                                  onPressed: () => choice.select(option),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ModelStatus(model),
          ],
        ),
      );
    });
  }

  Future<void> _pick(
    BuildContext context,
    ChatModel model,
    FileType type,
  ) async {
    if (!ModelChoice.isReady(model)) {
      return;
    }
    final file = await FilePicker.pickFile(
      type: type,
      allowedExtensions: type == FileType.custom ? const ['pdf'] : const [],
    );
    if (file != null && context.mounted) {
      await context.route.push(
        DynamicQuizPageRoute.to(
          file: file.xFile.path,
          type: type == FileType.image ? 'image' : 'pdf',
        ),
      );
    }
  }
}
