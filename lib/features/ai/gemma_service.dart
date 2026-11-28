import 'dart:typed_data';

import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma_litertlm/flutter_gemma_litertlm.dart';
import 'package:snap_cards/features/ai/ai_service.dart';
import 'package:snap_cards/features/ai/signals.dart';
import 'package:snap_cards/gen/assets.gen.dart';
import 'package:snap_cards/shared/shared.dart';

class GemmaService extends AiService {
  static final instance = GemmaService._();
  final model = Assets.ai.models.gemma4E2BIt;
  GemmaService._();

  @override
  Future<void> install() async {
    await FlutterGemma.initialize(
      inferenceEngines: const [LiteRtLmEngine()],
    );
    final gemma = FlutterGemma.installModel(
      modelType: ModelType.gemma4,
      fileType: ModelFileType.litertlm,
    );
    final fromAsset = gemma
        .fromAsset(model)
        .withProgress(
          (progress) => instalationProgress.value = progress,
        );
    await fromAsset.install();
  }

  @override
  ModelType modelType() {
    return ModelType.gemma4;
  }

  @override
  int maxTokens() {
    return 20000;
  }

  @override
  Future<String> sendText({
    required String systemPrompt,
    required String message,
  }) async {
    final gemma = await FlutterGemma.getActiveModel(
      maxTokens: maxTokens(),
      preferredBackend: .cpu,
    );

    final chat = await gemma.createChat(
      systemInstruction: systemPrompt,
    );
    await chat.addQueryChunk(
      Message.text(
        isUser: true,
        text: message,
      ),
    );

    final response = await chat.generateChatResponse();
    if (response is TextResponse) {
      return response.token;
    }
    throw Exception(
      'Unexpected response type: ${response.runtimeType}',
    );
  }

  @override
  Future<String> sendImage({
    required Uint8List imageBytes,
    required String systemPrompt,
  }) async {
    final gemma = await FlutterGemma.getActiveModel(
      supportImage: true,
      maxTokens: maxTokens(),
      preferredBackend: .cpu,
    );

    final chat = await gemma.createChat(
      systemInstruction: systemPrompt,
    );
    await chat.addQueryChunk(
      Message.imageOnly(
        imageBytes: await downscale(imageBytes),
        isUser: true,
      ),
    );

    final response = await chat.generateChatResponse();
    if (response is TextResponse) {
      return response.token;
    }
    throw Exception(
      'Unexpected response type: ${response.runtimeType}',
    );
  }
}
