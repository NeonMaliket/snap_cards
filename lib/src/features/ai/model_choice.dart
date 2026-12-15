import 'dart:async';

import 'package:snap_cards/src/features/ai/gemma_chat_model.dart';
import 'package:snap_cards/src/features/ai/system_chat_model.dart';
import 'package:spring_boot_starter_ai/spring_boot_starter_ai.dart';
import 'package:spring_boot_starter_flutter_signals/spring_boot_starter_flutter_signals.dart';

@Component()
class ModelChoice {
  ModelChoice(
    List<LocalChatModel> local,
    @Qualifier('anthropicChatModel') ChatModel claude,
  ) : models = [...local, claude];

  final List<ChatModel> models;
  final _subscriptions = <StreamSubscription<ModelReadiness>>[];
  bool _chosen = false;

  @Signal()
  int selectedIndex = 0;

  ChatModel get selected => models[selectedIndex];

  @PostConstruct()
  void follow() {
    for (final model in models.whereType<LocalChatModel>()) {
      _subscriptions.add(model.readinessChanges.listen((_) => _settle()));
    }
    _settle();
  }

  @PreDestroy()
  Future<void> stop() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }

  void select(ChatModel model) {
    _chosen = true;
    selectedIndex = models.indexOf(model);
  }

  void _settle() {
    if (!_chosen) {
      selectedIndex = models.indexWhere(_usable);
    }
  }

  static bool _usable(ChatModel model) =>
      model is! LocalChatModel || model.readiness is! ModelUnavailable;

  static bool isReady(ChatModel model) =>
      model is! LocalChatModel || model.readiness is ModelAvailable;

  static bool seesImages(ChatModel model) =>
      model is! LocalChatModel || model.capabilities.images;

  static String nameOf(ChatModel model) => switch (model) {
    SystemChatModel(:final name) => name,
    GemmaChatModel() => 'Gemma',
    AnthropicChatModel() => 'Claude',
    _ => '${model.runtimeType}',
  };
}

@Primary()
@Component()
class SelectedChatModel implements ChatModel {
  SelectedChatModel(this._choice);

  final ModelChoice _choice;

  @override
  Future<ChatResponse> call(Prompt prompt) => _choice.selected.call(prompt);

  @override
  Stream<ChatResponse> stream(Prompt prompt) => _choice.selected.stream(prompt);

  @override
  ChatOptions get defaultOptions => _choice.selected.defaultOptions;
}
