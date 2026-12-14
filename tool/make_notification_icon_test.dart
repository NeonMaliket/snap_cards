import 'dart:io';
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

Future<Uint8List> _silhouette(int size) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(size / 1024);
  Paint stroke(double width) => Paint()
    ..color = const Color(0xFFFFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  const sun = Offset(512, 470);
  canvas
    ..saveLayer(const Rect.fromLTWH(0, 0, 1024, 1024), Paint())
    ..drawCircle(sun, 330, Paint()..color = const Color(0xFFFFFFFF));
  for (var i = 0; i < 4; i++) {
    canvas.drawRect(
      Rect.fromLTWH(0, 500 + i * 70.0, 1024, 26.0 + i * 12),
      Paint()..blendMode = BlendMode.clear,
    );
  }
  canvas
    ..drawRect(
      const Rect.fromLTWH(0, 800, 1024, 224),
      Paint()..blendMode = BlendMode.clear,
    )
    ..restore()
    ..drawLine(const Offset(150, 1040), const Offset(450, 840), stroke(60))
    ..drawLine(const Offset(874, 1040), const Offset(574, 840), stroke(60))
    ..drawLine(const Offset(512, 870), const Offset(512, 920), stroke(40))
    ..drawLine(const Offset(512, 970), const Offset(512, 1040), stroke(48));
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
