import 'package:snap_cards/src/features/ai/apple_chat_model.dart';
import 'package:snap_cards/src/features/ai/gemma_chat_model.dart';
import 'package:snap_cards/src/features/scene/local_generation.dart';
import 'package:spring_boot_starter_ai/spring_boot_starter_ai.dart';
import 'package:spring_boot_starter_flutter_signals/spring_boot_starter_flutter_signals.dart';

@Component()
class ModelChoice {
  ModelChoice(
    List<LocalChatModel> local,
    @Qualifier('anthropicChatModel') ChatModel claude,
  ) : models = [...local, claude];

  final List<ChatModel> models;

  @Signal()
  int selectedIndex = 0;

  ChatModel get selected => models[selectedIndex];

  void select(ChatModel model) => selectedIndex = models.indexOf(model);

  static bool isReady(ChatModel model) =>
      model is! LocalChatModel || model.readiness is ModelAvailable;

  static bool seesImages(ChatModel model) =>
      model is! LocalChatModel || model.capabilities.images;

  static String nameOf(ChatModel model) => switch (model) {
    AppleChatModel() => 'Apple',
    GemmaChatModel() => 'Gemma',
    AnthropicChatModel() => 'Claude',
    _ => '${model.runtimeType}',
  };
}

@Component()
@Primary()
class SelectedChatModel implements ChatModel {
  SelectedChatModel(this._choice, this._generation);

  final ModelChoice _choice;
  final LocalGeneration _generation;

  @override
  Future<ChatResponse> call(Prompt prompt) => switch (_choice.selected) {
    final LocalChatModel local => _generation.during(local.call(prompt)),
    final model => model.call(prompt),
  };

  @override
  Stream<ChatResponse> stream(Prompt prompt) => switch (_choice.selected) {
    final LocalChatModel local => _generation.whileListening(
      local.stream(prompt),
    ),
    final model => model.stream(prompt),
  };

  @override
  ChatOptions get defaultOptions => _choice.selected.defaultOptions;
}
