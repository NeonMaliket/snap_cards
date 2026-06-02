import 'dart:typed_data';

import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:snap_cards/features/gemma/signals.dart';
import 'package:snap_cards/gen/assets.gen.dart';

class GemmaService {
  static final instance = GemmaService._();
  final model = Assets.ai.models.gemma4E2BIt;
  GemmaService._();

  Future<void> install() async {
    await FlutterGemma.initialize();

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
    gemmaInstalled.value = true;
  }

  Future<String> sendImage({
    required Uint8List imageBytes,
    required String message,
  }) async {
    final gemma = await FlutterGemma.getActiveModel(
      supportImage: true,
      maxTokens: 2048,
      preferredBackend: .cpu,
    );

    final chat = await gemma.createChat();
    await chat.addQueryChunk(
      Message.imageOnly(
        imageBytes: imageBytes,
        isUser: true,
        text: message,
      ),
    );

    final response = await chat.generateChatResponse();
    if (response is TextResponse) {
      return response.token;
    }
    return "";
  }
}
