import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';

@Component()
class SakuraAtlas {
  static const frames = 4;
  static const _cell = 256.0;
  static const _rim = Color(0xFFFF4FC8);
  static const _body = Color(0xFFFFB3E6);
  static const _core = Color(0xFFFFF4FB);

  Future<fs.Texture2D> create() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var frame = 0; frame < frames; frame++) {
      canvas
        ..save()
        ..translate(frame * _cell + _cell / 2, _cell / 2);
      switch (frame) {
        case 0:
          _blossom(canvas, 5, 0, 1);
        case 1:
          _blossom(canvas, 5, pi / 5, 0.8);
        case 2:
          _petal(canvas, 1.15);
        default:
          _blossom(canvas, 4, pi / 4, 0.9);
      }
      canvas.restore();
    }
    final image = await recorder.endRecording().toImage(
      (frames * _cell).toInt(),
      _cell.toInt(),
    );
    return fs.Texture2D.fromImage(image);
  }

  void _blossom(Canvas canvas, int petals, double turn, double scale) {
    canvas.rotate(turn);
    for (var i = 0; i < petals; i++) {
      canvas
        ..save()
        ..rotate(i * 2 * pi / petals);
      _petal(canvas, scale);
      canvas.restore();
    }
    canvas.drawCircle(
      Offset.zero,
      16 * scale,
      Paint()
        ..color = _core
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  void _petal(Canvas canvas, double scale) {
    final length = 108 * scale;
    final width = 40 * scale;
    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        -width * 1.2,
        -length * 0.25,
        -width * 1.1,
        -length * 0.95,
        -8,
        -length,
      )
      ..lineTo(0, -length * 0.9)
      ..lineTo(8, -length)
      ..cubicTo(width * 1.1, -length * 0.95, width * 1.2, -length * 0.25, 0, 0)
      ..close();
    final shader = ui.Gradient.radial(
      Offset.zero,
      length,
      [_core, _body, _rim],
      const [0.0, 0.45, 1.0],
    );
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = _rim.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      )
      ..drawPath(path, Paint()..shader = shader)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _rim,
      );
  }
}
