import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

class GradientLabel extends StatelessWidget {
  const GradientLabel(
    this.text, {
    super.key,
    required this.style,
    required this.colors,
  });

  final String text;
  final TextStyle style;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final label = style.copyWith(
      color: const Color(0xFFFFFFFF),
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
    );
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) =>
          LinearGradient(colors: colors).createShader(bounds),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Text(text, style: label),
          ),
          Text(text, style: label),
        ],
      ),
    );
  }
}
