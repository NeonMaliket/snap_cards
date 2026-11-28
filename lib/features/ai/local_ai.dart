import 'dart:typed_data';

import 'package:flutter_gemma/core/model.dart';
import 'package:flutter_local_ai/flutter_local_ai.dart';
import 'package:snap_cards/features/ai/ai_service.dart';
import 'package:snap_cards/features/ai/prompts.dart';
import 'package:snap_cards/features/ai/schema.dart';
import 'package:snap_cards/features/ai/signals.dart';

class LocalAi extends AiService {
  static final LocalAi instance = LocalAi._();
  final FlutterLocalAi aiEngine = FlutterLocalAi();

  LocalAi._();

  @override
  Future<void> install() async {
    await aiEngine.initialize();
  }

  @override
  ModelType modelType() {
    return ModelType.general;
  }

  @override
  bool supportsImages() {
    return false;
  }

  Future<bool> isLocalModelAvailable() async {
    return await aiEngine.isAvailable();
  }

  @override
  int maxTokens() {
    return 1500;
  }

  @override
  Future<String> sendText({
    required String systemPrompt,
    required String message,
  }) async {
    final genUi = useGenAi.value;
    final schema = genUi ? null : quizSchema;
    final result = await aiEngine.generateText(
      prompt: message,
      instructions: genUi ? quizGenUiLocalPrompt : systemPrompt,
      config: GenerationConfig(
        maxTokens: maxTokens(),
        topK: 1,
        responseFormat: schema == null
            ? ResponseFormat.text
            : ResponseFormat.json,
        schema: schema,
      ),
    );
    return result.text;
  }

  @override
  Future<String> sendImage({
    required Uint8List imageBytes,
    required String systemPrompt,
  }) {
    throw UnsupportedError('Images not supported by Local AI');
  }
}
