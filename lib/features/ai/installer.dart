import 'package:signals/signals.dart';
import 'package:snap_cards/features/ai/ai_service.dart';
import 'package:snap_cards/features/ai/gemma_service.dart';
import 'package:snap_cards/features/ai/groq_ai.dart';
import 'package:snap_cards/features/ai/local_ai.dart';
import 'package:snap_cards/features/ai/signals.dart';

final activeAiService = computed<AiService>(() {
  if (useGemma.value) {
    return GemmaService.instance;
  } else if (useLocalAi.value) {
    return LocalAi.instance;
  } else {
    return GroqAi.instance;
  }
});

AiService get aiService => untracked(() => activeAiService.value);

Future<void> install() async {
  try {
    gemmaInstalled.value = false;
    gemmaInstallError.value = null;
    await aiService.install();
    gemmaInstalled.value = true;
  } catch (e) {
    gemmaInstallError.value = e.toString();
  }
}
