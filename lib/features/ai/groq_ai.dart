import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gemma/core/model.dart';
import 'package:http/http.dart' as http;
import 'package:snap_cards/features/ai/ai_service.dart';
import 'package:snap_cards/shared/shared.dart';

class GroqAi extends AiService {
  static final GroqAi instance = GroqAi._();
  late final Uri _endpoint;
  late final String _token;
  bool _initialized = false;

  GroqAi._();

  @override
  Future<void> install() async {
    if (!_initialized) {
      _token = dotenv.get('GROQ_TOKEN');
      _endpoint = Uri.parse(dotenv.get('GROQ_URL'));
      _initialized = true;
    }
  }

  @override
  Future<String> sendImage({
    required Uint8List imageBytes,
    required String systemPrompt,
  }) async {
    final resized = await downscale(imageBytes);

    return _sendRequest(
      systemPrompt: systemPrompt,
      content: [
        {
          'type': 'image_url',
          'image_url': {
            'url': 'data:image/jpeg;base64,${base64Encode(resized)}',
          },
        },
      ],
    );
  }

  @override
  Future<String> sendText({
    required String systemPrompt,
    required String message,
  }) {
    return _sendRequest(
      systemPrompt: systemPrompt,
      content: [
        {
          'type': 'text',
          'text': message,
        },
      ],
    );
  }

  Future<String> _sendRequest({
    String model = 'qwen/qwen3.6-27b',
    required String systemPrompt,
    required List<Map<String, Object>> content,
  }) async {
    final response = await http.post(
      _endpoint,
      headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'reasoning_effort': 'none',
        'max_completion_tokens': maxTokens(),
        'messages': [
          {
            'role': 'system',
            'content': systemPrompt,
          },
          {
            'role': 'user',
            'content': content,
          },
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Groq request failed: ${response.statusCode} ${response.body}',
      );
    }

    final json =
        jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>;
    final message = choices.first as Map<String, dynamic>;

    if (message['finish_reason'] == 'length') {
      throw Exception(
        'Groq response was truncated at ${maxTokens()} tokens',
      );
    }

    return (message['message'] as Map<String, dynamic>)['content']
        as String;
  }

  @override
  int maxTokens() {
    return 4096;
  }

  @override
  ModelType modelType() {
    return ModelType.qwen3;
  }
}
