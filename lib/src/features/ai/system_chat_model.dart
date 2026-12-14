import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_local_ai/flutter_local_ai.dart'
    show
        LocalAi,
        LocalAiAvailability,
        LocalAiBackendCapabilities,
        LocalAiGenerationOverrides,
        LocalAiModel,
        LocalAiSession,
        LocalAiTool;
import 'package:snap_cards/spring_gen/log.spring.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Log()
@Order(1)
@Component()
class SystemChatModel extends LocalChatModel {
  SystemChatModel(
    this._estimator,
    @Value(r'${snap-cards.system-model.name:System}') this.name,
    @Value(r'${snap-cards.system-model.context-window:4096}')
    this._contextWindow,
  );

  static const _maxOutputTokens = 1500;
  static const _conversation = ConversationText();

  final TokenCountEstimator _estimator;
  final String name;
  final int _contextWindow;

  LocalAiModel? _model;
  LocalAiBackendCapabilities? _backend;

  @override
  ModelCapabilities get capabilities => ModelCapabilities(
    contextWindow: _contextWindow,
    maxOutputTokens: _maxOutputTokens,
    tools: _backend?.supportsToolCalling ?? false,
    images: _backend?.supportsVision ?? false,
  );

  @override
  ChatOptions get defaultOptions =>
      const ChatOptions(maxTokens: _maxOutputTokens, topK: 1);

  @PostConstruct()
  Future<void> start() => prepare();

  @PreDestroy()
  Future<void> stop() async => _model?.close();

  @override
  Future<void> prepare([ProgressSink? progress]) async {
    readiness = const ModelPreparing();
    try {
      readiness = await _open();
    } on Exception catch (error, stackTrace) {
      log.warning(
        'On-device model failed to start',
        error: error,
        stackTrace: stackTrace,
      );
      readiness = ModelUnavailable('$error');
    }
  }

  Future<ModelReadiness> _open() async {
    if (await LocalAi.availability() != LocalAiAvailability.available) {
      final reason = await LocalAi.availabilityReason();
      log.warning('On-device model unavailable: $reason');
      return ModelUnavailable(reason);
    }
    final backend = _backend = await LocalAi.capabilities();
    _model ??= await LocalAiModel.create(supportImage: backend.supportsVision);
    log.info(
      '${backend.apiName} ready '
      '(tools: ${_yesNo(backend.supportsToolCalling)}, '
      'exact tokens: ${_yesNo(backend.supportsTokenCount)}, '
      'images: ${_yesNo(backend.supportsVision)})',
    );
    return const ModelAvailable();
  }

  @override
  Stream<ChatResponse> generate(Prompt prompt) async* {
    final model = _model ?? (throw StateError('The model is not ready'));
    final options = defaultOptions.mergedWith(prompt.options);
    final toolResults = <String>[];
    final session = await model.openSession(
      systemInstruction: _conversation.instructionsOf(prompt),
      tools: _tools(options, toolResults),
    );
    try {
      final text = await _answer(
        session,
        _conversation.textOf(prompt),
        _images(prompt),
        options,
      );
      log.trace('Model answer:\n$text');
      yield ChatResponse(
        [
          Generation(
            AssistantMessage.text(text),
            metadata: const ChatGenerationMetadata(finishReason: 'stop'),
          ),
        ],
        metadata: ChatResponseMetadata(
          model: _backend?.apiName,
          usage: Usage(
            promptTokens: await _count(
              session,
              _input(prompt, options, toolResults),
            ),
            completionTokens: await _count(session, text),
          ),
        ),
      );
    } finally {
      await session.close();
    }
  }

  List<LocalAiTool>? _tools(ChatOptions options, List<String> results) {
    if (!capabilities.tools || options.toolCallbacks.isEmpty) {
      return null;
    }
    final context = ToolContext(options.toolContext);
    log.debug(
      'Tools: ${options.toolCallbacks.map((t) => t.definition.name).join(', ')}',
    );
    return [
      for (final tool in options.toolCallbacks)
        LocalAiTool(
          name: tool.definition.name,
          description: tool.definition.description,
          parameterSchema: tool.definition.inputSchema,
          onCall: (arguments) async {
            final result = await tool.call(jsonEncode(arguments), context);
            results.add(result);
            return jsonDecode(result);
          },
        ),
    ];
  }

  Future<String> _answer(
    LocalAiSession session,
    String text,
    List<Uint8List> images,
    ChatOptions options,
  ) async {
    for (final image in images) {
      await session.addImage(image);
    }
    await session.addQueryChunk(text);
    final overrides = LocalAiGenerationOverrides(
      temperature: options.temperature,
      topP: options.topP,
      topK: options.topK,
      maxOutputTokens: options.maxTokens ?? _maxOutputTokens,
    );
    return session.getResponse(overrides: overrides);
  }

  static List<Uint8List> _images(Prompt prompt) => [
    for (final message in prompt.messages)
      for (final media in message.media)
        if (media.mimeType.startsWith('image/') && media.bytes != null)
          media.bytes!,
  ];

  String _input(
    Prompt prompt,
    ChatOptions options,
    List<String> toolResults,
  ) => [
    ?_conversation.instructionsOf(prompt),
    _conversation.textOf(prompt),
    for (final tool in options.toolCallbacks)
      '${tool.definition.name}: ${tool.definition.description}',
    ...toolResults,
  ].join('\n');

  Future<int> _count(LocalAiSession session, String text) async {
    if (!(_backend?.supportsTokenCount ?? false)) {
      return _estimator.estimate(text);
    }
    try {
      return await session.sizeInTokens(text);
    } on Exception catch (error) {
      log.warning('On-device tokenizer failed, estimating instead: $error');
      return _estimator.estimate(text);
    }
  }

  static String _yesNo(bool value) => value ? 'yes' : 'no';
}
