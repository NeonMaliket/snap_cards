import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/dynamic_quiz/quiz_selections.dart';
import 'package:snap_cards/src/features/quiz/components/quiz_status.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_card_mapping.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_generator.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_results.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_surface.dart';
import 'package:snap_cards/src/shared/shared.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart'
    show
        A2uiEntryKind,
        A2uiSurface,
        SpringState,
        SpringStatefulWidget,
        SurfaceModel,
        ComponentImplementation;
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart'
    show RouteBuildContext;
import 'package:spring_boot_starter_flutter_signals/spring_boot_starter_flutter_signals.dart'
    show Watch;

typedef DynamicQuizBeans = (
  QuizGenerator,
  QuizSurface,
  QuizSelections,
  QuizResults,
);

class DynamicQuiz extends SpringStatefulWidget<DynamicQuizBeans> {
  const DynamicQuiz({super.key, required String this.path, this.image = false})
    : retake = null;

  const DynamicQuiz.retake({super.key, required QuizModel this.retake})
    : path = null,
      image = false;

  final String? path;
  final QuizModel? retake;
  final bool image;

  @override
  State<DynamicQuiz> createState() => _DynamicQuizState();
}

class _DynamicQuizState extends SpringState<DynamicQuiz, DynamicQuizBeans> {
  QuizConversation? _generated;
  QuizRender? _retake;

  @override
  void initState() {
    super.initState();
    final (generator, surface, selections, _) = beans;
    selections.clear();
    switch (widget.retake) {
      case final retake?:
        _retake = surface.render(retake.toComponent());
      case null:
        unawaited(_generate(generator));
    }
  }

  Future<void> _generate(QuizGenerator generator) async {
    final generated = await generator.generate(
      widget.path!,
      image: widget.image,
    );
    if (!mounted) {
      return generated.$1.dispose();
    }
    generated.$1.addListener(_changed);
    setState(() => _generated = generated);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _generated?.$1
      ?..removeListener(_changed)
      ..dispose();
    _retake?.$1.dispose();
    super.dispose();
  }

  SurfaceModel<ComponentImplementation>? get _surface =>
      _retake?.$2 ??
      _generated?.$1.entries
          .where((entry) => entry.kind == A2uiEntryKind.surface)
          .lastOrNull
          ?.surface;

  bool get _failed {
    final conversation = _generated?.$1;
    return conversation != null && !conversation.busy && _surface == null;
  }

  void _retry() {
    _generated?.$1.dispose();
    setState(() => _generated = null);
    unawaited(_generate(beans.$1));
  }

  void _check() {
    final (_, _, selections, results) = beans;
    results.save(
      selections.quiz!.title,
      selections.report,
      stats: _generated?.$2.stats,
    );
    context.route
      ..pop()
      ..push(QuizResultPageRoute.to());
  }

  @override
  Widget build(BuildContext context) {
    final surface = _surface;
    if (_failed) {
      return QuizFailure(
        text: 'The quiz could not be created',
        onRetry: _retry,
      );
    }
    if (surface == null) {
      return const QuizLoading();
    }
    final selections = beans.$3;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          A2uiSurface(key: ObjectKey(surface), surface: surface),
          Padding(
            padding: const .symmetric(horizontal: 20),
            child: Column(
              spacing: 10,
              children: [
                Watch(
                  (context) => SnapBox.button(
                    'Check',
                    width: double.infinity,
                    height: 50,
                    style: context.theme.styles.goButton,
                    onPressed: selections.isComplete ? _check : null,
                  ),
                ),
                const MenuButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
