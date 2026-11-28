import 'dart:typed_data';

import 'package:flutter_gemma/core/model.dart';

abstract class AiService {
  Future<void> install();

  ModelType modelType();

  int maxTokens();

  bool supportsImages() {
    return true;
  }

  Future<String> sendText({
    required String systemPrompt,
    required String message,
  });

  Future<String> sendImage({
    required Uint8List imageBytes,
    required String systemPrompt,
  });
}
