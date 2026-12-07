import 'dart:math' show max;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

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
  late final _shader = widget.program.fragmentShader();

  @override
  void dispose() {
    _shader.dispose();
    super.dispose();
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
