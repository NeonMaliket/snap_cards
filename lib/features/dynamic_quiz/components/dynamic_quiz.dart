import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:signals/signals_flutter.dart';
import 'package:snap_cards/features/ai/prompts.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/quiz_answer_catalog_item.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/quiz_card_catalog_item.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/quiz_title_catalog_item.dart';
import 'package:snap_cards/features/dynamic_quiz/quiz_registry.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/service/quiz_service.dart';
import 'package:snap_cards/features/quiz/signals.dart';
import 'package:snap_cards/shared/shared.dart';
import 'package:snap_cards/src/bindings/bindings.dart';

class DynamicQuiz extends StatefulWidget {
  const DynamicQuiz({
    super.key,
    required this.quizParams,
  });

  final QuizParams quizParams;

  @override
  State<DynamicQuiz> createState() => _DynamicQuizState();
}

class _DynamicQuizState extends State<DynamicQuiz> {
  final DynamicQuizRegistry _registry = DynamicQuizRegistry();
  late final Catalog _catalog;
  late final A2uiTransportAdapter _transport;
  late final SurfaceController _controller;
  late final Conversation _conversation;

  @override
  void initState() {
    super.initState();
    _catalog = BasicCatalogItems.asCatalog().copyWith(
      newItems: [
        quizTitleCatalogItem(_registry),
        quizCardCatalogItem(_registry),
        quizAnswerCatalogItem(_registry),
      ],
    );
    _controller = SurfaceController(catalogs: [_catalog]);
    _transport = A2uiTransportAdapter(onSend: _onSend);
    _conversation = Conversation(
      controller: _controller,
      transport: _transport,
    );
    unawaited(_generate());
  }

  @override
  void dispose() {
    _registry.dispose();
    _conversation.dispose();
    _transport.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _conversation.state,
      builder: (context, state, _) {
        if (state.surfaces.isEmpty) {
          return const Loader();
        }
        return SingleChildScrollView(
          child: Column(
            children: [
              for (final id in state.surfaces)
                Surface(surfaceContext: _controller.contextFor(id)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ).copyWith(bottom: 10),
                child: Column(
                  spacing: 10,
                  children: [
                    SignalBuilder(
                      builder: (_) {
                        final ready = _registry.isComplete;
                        return SnapButton(
                          title: 'Check',
                          height: 50,
                          width: double.infinity,
                          color: ready
                              ? Colors.lightGreen
                              : Colors.blueGrey,
                          onClick: ready ? _submit : () {},
                        );
                      },
                    ),
                    const SizedBox(
                      width: double.infinity,
                      child: MenuButton(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _submit() {
    final model = _registry.asModel();
    if (model.questions.isEmpty) {
      return;
    }

    lastQuiz.value = model;
    quizReport.value = _registry.report();
    StoreQuizSignal(quiz: model.toEntity()).sendSignalToRust();
    Navigator.pushReplacementNamed(context, '/quiz/result');
  }

  Future<void> _onSend(ChatMessage message) async {
    for (final part in message.parts) {
      if (part is DataPart) {
        debugPrint('GenUI report: ${utf8.decode(part.bytes)}');
      }
    }
  }

  Future<void> _generate() async {
    try {
      final response = await generateQuizContent(
        params: widget.quizParams,
        systemPrompt: quizGenUiPrompt,
      );

      debugPrint('GenUI model response:\n$response');
      _dispatch(response);
    } catch (e, st) {
      debugPrint('GenUI generation failed: $e\n$st');
    }
  }

  void _dispatch(String response) {
    final components = <Component>[];
    for (final match in RegExp(r'\{[\s\S]*?\}\s*(?=```|$)').allMatches(response)) {
      final decoded = jsonDecode(match.group(0)!);
      if (decoded is! JsonMap) continue;
      for (final container in [
        decoded,
        decoded['createSurface'],
        decoded['updateComponents'],
      ]) {
        if (container is! JsonMap) continue;
        final list = container['components'];
        if (list is! List) continue;
        for (final item in list) {
          if (item is JsonMap) components.add(Component.fromJson(item));
        }
      }
    }

    _transport.addMessage(
      const CreateSurface(
        surfaceId: 'quiz',
        catalogId: 'https://a2ui.org/specification/v0_9/basic_catalog.json',
        sendDataModel: true,
      ),
    );
    _transport.addMessage(
      UpdateComponents(surfaceId: 'quiz', components: components),
    );
  }
}
