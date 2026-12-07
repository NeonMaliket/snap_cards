import 'dart:async';
import 'dart:math' show max;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/shared/content_transition_kind.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';

@Component()
@Log()
@ContentTransitionKind('glitch')
class GlitchTransitionKind implements TransitionKind {
  GlitchTransitionKind() {
    ui.FragmentProgram.fromAsset('shaders/glitch.frag').then<void>(
      (program) => _program = program,
      onError: (Object error) => log.warning('No glitch shader: $error'),
    );
  }

  ui.FragmentProgram? _program;

  @override
  Widget build(Widget child, Animation<double> animation) => switch (_program) {
    final program? => GlitchTransition(
      program: program,
      animation: animation,
      child: child,
    ),
    null => child,
  };
}

class GlitchTransition extends StatefulWidget {
  const GlitchTransition({
    super.key,
    required this.program,
    required this.animation,
    required this.child,
  });

  final ui.FragmentProgram program;
  final Animation<double> animation;
  final Widget child;

  @override
  State<GlitchTransition> createState() => _GlitchTransitionState();
}

class _GlitchTransitionState extends State<GlitchTransition> {
  static const _buzz = [
    (0, HapticFeedback.heavyImpact),
    (45, HapticFeedback.lightImpact),
    (30, HapticFeedback.mediumImpact),
    (80, HapticFeedback.lightImpact),
    (40, HapticFeedback.heavyImpact),
  ];

  late final _shader = widget.program.fragmentShader();

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_moved);
    _moved(widget.animation.status);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_moved);
    _shader.dispose();
    super.dispose();
  }

  void _moved(AnimationStatus status) {
    if (status == AnimationStatus.forward ||
        status == AnimationStatus.reverse) {
      unawaited(_vibrate());
    }
  }

  Future<void> _vibrate() async {
    for (final (pause, impact) in _buzz) {
      await Future<void>.delayed(Duration(milliseconds: pause));
      await impact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaving =
        ModalRoute.of(context)?.secondaryAnimation ?? kAlwaysDismissedAnimation;
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: Listenable.merge([widget.animation, leaving]),
        child: widget.child,
        builder: (context, child) {
          final coming = widget.animation.value;
          final going = leaving.value;
          final visible = coming >= 0.5 && going <= 0.5;
          final strength = visible
              ? max(
                  1 - Curves.easeOutCubic.transform((coming - 0.5) * 2),
                  Curves.easeInCubic.transform(going * 2),
                )
              : 0.0;
          _shader
            ..setFloat(0, box.maxWidth)
            ..setFloat(1, box.maxHeight)
            ..setFloat(2, strength)
            ..setFloat(3, ((coming + going) * 30).floorToDouble());
          return Opacity(
            opacity: visible ? 1 : 0,
            child: ImageFiltered(
              enabled: strength > 0,
              imageFilter: ui.ImageFilter.shader(_shader),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
