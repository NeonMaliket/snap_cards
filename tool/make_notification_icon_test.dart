import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _sizes = {
  'mdpi': 24,
  'hdpi': 36,
  'xhdpi': 48,
  'xxhdpi': 72,
  'xxxhdpi': 96,
};

Path _frame() {
  const rect = Rect.fromLTRB(190, 120, 834, 904);
  const cut = 120.0;
  return Path()
    ..moveTo(rect.left + cut, rect.top)
    ..lineTo(rect.right, rect.top)
    ..lineTo(rect.right, rect.bottom - cut)
    ..lineTo(rect.right - cut, rect.bottom)
    ..lineTo(rect.left, rect.bottom)
    ..lineTo(rect.left, rect.top + cut)
    ..close();
}

Path _question() {
  const s = 330.0;
  const top = Offset(512, 440);
  final end = Offset(
    top.dx + s * 0.5 * math.cos(0.2 * math.pi),
    top.dy + s * 0.5 * math.sin(0.2 * math.pi),
  );
  return Path()
    ..moveTo(top.dx - s * 0.5, top.dy)
    ..arcTo(
      Rect.fromCenter(center: top, width: s, height: s),
      math.pi,
      1.2 * math.pi,
      false,
    )
    ..cubicTo(
      end.dx - s * 0.12,
      end.dy + s * 0.14,
      512,
      top.dy + s * 0.5,
      512,
      top.dy + s * 0.78,
    );
}

Future<Uint8List> _silhouette(int size) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(size / 1024);
  Paint stroke(double width) => Paint()
    ..color = const Color(0xFFFFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  canvas
    ..drawPath(_frame(), stroke(76))
    ..drawPath(_question(), stroke(96))
    ..drawCircle(
      const Offset(512, 760),
      52,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}

void main() {
  test('renders the notification icons', () async {
    for (final MapEntry(:key, :value) in _sizes.entries) {
      final directory = Directory('android/app/src/main/res/drawable-$key')
        ..createSync(recursive: true);
      File('${directory.path}/ic_notification.png')
          .writeAsBytesSync(await _silhouette(value));
    }
    final codec = await ui.instantiateImageCodec(
      File('assets/icon/app_icon.png').readAsBytesSync(),
      targetWidth: 192,
      targetHeight: 192,
    );
    final frame = await codec.getNextFrame();
    final large = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory('android/app/src/main/res/drawable-nodpi')
      ..createSync(recursive: true);
    File('${directory.path}/ic_notification_large.png')
        .writeAsBytesSync(large!.buffer.asUint8List());
  });
}
