import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';

@ThemeLoaderKind('neon-wave')
class NeonWaveLoader extends ThemeLoaderPainter<NeonWaveLoaderProps> {
  const NeonWaveLoader();

  @override
  void paint(Canvas canvas, Size size, LoaderFrame<NeonWaveLoaderProps> frame) {
    final props = frame.props;
    final time = frame.track('wave') * 2 * math.pi;
    final path = _wave(size, time);
    final shader = LinearGradient(
      colors: [props.primary, props.accent],
    ).createShader(Offset.zero & size);
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..shader = shader
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, props.glow),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..shader = shader,
      );
  }

  Path _wave(Size size, double time) {
    final path = Path();
    final middle = size.height / 2;
    for (var x = 0.0; x <= size.width; x += 1.5) {
      final u = x / size.width;
      final envelope = math.pow(math.sin(u * math.pi), 2).toDouble();
      final voice =
          math.sin(u * 18 - time * 3) * 0.5 +
          math.sin(u * 31 + time * 5) * 0.3 +
          math.sin(u * 53 - time * 8) * 0.2;
      final loudness = 0.55 + 0.45 * math.sin(time + u * 2);
      final y = middle + envelope * loudness * voice * size.height * 0.45;
      x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path;
  }
}
