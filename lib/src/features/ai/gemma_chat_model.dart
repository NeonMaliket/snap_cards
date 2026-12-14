import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_edge_ai/flutter_edge_ai.dart' as edge;
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'package:snap_cards/spring_gen/log.spring.dart';
import 'package:snap_cards/src/features/ai/model_installed.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Component()
@Order(2)
@Log()
class GemmaChatModel extends LocalChatModel {
  GemmaChatModel(
    @Value(r'${snap-cards.gemma.url}') this._url,
    this._events,
  );

  static const name = 'Gemma 4 E2B';
  static const _contextWindow = 8192;
  static const _tokensPerImage = 280;
  static const _conversationText = ConversationText();

  final String _url;
  final ApplicationEventPublisher _events;
  edge.InferenceModel? _model;

  @override
  ModelCapabilities get capabilities => const ModelCapabilities(
    contextWindow: _contextWindow,
    maxOutputTokens: 1500,
    tools: true,
    images: true,
  );

  @override
  ChatOptions get defaultOptions => const ChatOptions(maxTokens: 1500, topK: 1);

  @PostConstruct()
  void start() => unawaited(prepare());

  @PreDestroy()
  Future<void> stop() async => _model?.close();

  @override
  Future<void> prepare([ProgressSink? progress]) async {
    readiness = const ModelPreparing();
    try {
      await edge.FlutterEdgeAi.initialize(
        inferenceEngines: const [LiteRtLmEngine()],
      );
      final fresh = !await edge.FlutterEdgeAi.isModelInstalled(_filename);
      await _installer(progress).install();
      readiness = const ModelPreparing();
      _model = await edge.FlutterEdgeAi.getActiveModel(
        maxTokens: _contextWindow,
        preferredBackend: edge.PreferredBackend.cpu,
        preferredVisionBackend: edge.PreferredBackend.cpu,
        supportImage: true,
      );
      log.info('$name ready');
      if (fresh) {
        _events.publishEvent(const ModelInstalled(name));
      }
      readiness = const ModelAvailable();
    } on Exception catch (error, stackTrace) {
      log.warning(
        '$name failed to start',
        error: error,
        stackTrace: stackTrace,
      );
      readiness = ModelUnavailable('$error');
    }
  }

  String get _filename => Uri.parse(_url).pathSegments.last;

  edge.InferenceInstallationBuilder _installer(ProgressSink? progress) =>
      edge.FlutterEdgeAi.installModel(
        modelType: edge.ModelType.gemma4,
        fileType: edge.ModelFileType.litertlm,
      ).fromNetwork(_url).withProgress((percent) {
        readiness = ModelPreparing(percent / 100);
        progress?.call(percent / 100);
      });

  @override
  Stream<ChatResponse> generate(Prompt prompt) async* {
    final options = defaultOptions.mergedWith(prompt.options);
    final tools = _tools(options);
    final instructions = _conversationText.instructionsOf(prompt);
    final images = _images(prompt);
    final chat = await _model!.openChat(
      systemInstruction: instructions,
      supportImage: true,
      tools: tools,
      supportsFunctionCalls: tools.isNotEmpty,
      topK: options.topK,
      maxOutputTokens: options.maxTokens,
    );
    try {
      final text = _conversationText.textOf(prompt);
      await chat.addQueryChunk(
        edge.Message.withImages(
          text: text,
          imageBytes: images,
          isUser: true,
        ),
      );
      final generation = _generation(await chat.generateChatResponse());
      yield ChatResponse(
        [generation],
        metadata: ChatResponseMetadata(
          model: name,
          usage: Usage(
            promptTokens:
                await chat.session.sizeInTokens('$instructions\n$text') +
                images.length * _tokensPerImage,
            completionTokens: await chat.session.sizeInTokens(
              generation.output.text,
            ),
          ),
        ),
      );
    } finally {
      await chat.close();
    }
  }

  Generation _generation(edge.ModelResponse response) => switch (response) {
    edge.FunctionCallResponse() => _toolCalls([response]),
    edge.ParallelFunctionCallResponse(:final calls) => _toolCalls(calls),
    edge.TextResponse(:final token) => Generation(AssistantMessage.text(token)),
    _ => Generation(AssistantMessage.text('')),
  };

  Generation _toolCalls(List<edge.FunctionCallResponse> calls) => Generation(
    AssistantMessage([
      for (final (index, call) in calls.indexed)
        ToolCallPart(
          id: '$index',
          name: call.name,
          arguments: jsonEncode(call.args),
        ),
    ]),
    metadata: const ChatGenerationMetadata(
      category: FinishReasonCategory.toolCall,
    ),
  );

  static List<edge.Tool> _tools(ChatOptions options) => [
    for (final tool in options.toolCallbacks)
      edge.Tool(
        name: tool.definition.name,
        description: tool.definition.description,
        parameters: tool.definition.inputSchema,
      ),
  ];

  static List<Uint8List> _images(Prompt prompt) => [
    for (final message in prompt.messages)
      for (final media in message.media)
        if (media.mimeType.startsWith('image/') && media.bytes != null)
          Uint8List.fromList(media.bytes!),
  ];
}
