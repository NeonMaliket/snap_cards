import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;

class _Tube {
  const _Tube(this.color, this.core);

  final Color color;
  final Color core;

  static const mint = _Tube(Color(0xFF2CF2A6), Color(0xFFE3FFF3));
  static const pink = _Tube(Color(0xFFFF3FB4), Color(0xFFFFE3F4));
  static const cream = _Tube(Color(0xFFFFC27A), Color(0xFFFFF4DE));

  void draw(Canvas canvas, Path path, double width, {bool fill = false}) {
    Paint paint(double stroke, Color color, double blur) {
      final p = Paint()
        ..color = color
        ..style = fill ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      if (blur > 0) {
        p.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      }
      return p;
    }

    canvas
      ..drawPath(path, paint(width * 4.2, color.withValues(alpha: 0.5), 46))
      ..drawPath(path, paint(width * 2.2, color.withValues(alpha: 0.85), 14))
      ..drawPath(path, paint(width, color, 0))
      ..drawPath(path, paint(width * 0.38, core, 0));
  }
}

class _Icon extends CustomPainter {
  const _Icon();

  @override
  void paint(Canvas canvas, Size size) {
    _wall(canvas, size);
    canvas.drawPath(_frame(), Paint()..color = const Color(0xB8050212));
    _Tube.mint.draw(canvas, _frame(), 15);
    _Tube.pink.draw(canvas, _question(const Offset(_size / 2, 400), 250), 19);
    _Tube.pink.draw(
      canvas,
      Path()..addOval(
        Rect.fromCenter(
          center: const Offset(_size / 2, 662),
          width: 46,
          height: 46,
        ),
      ),
      12,
    );
    for (final x in [-130.0, 0.0, 130.0]) {
      _Tube.cream.draw(
        canvas,
        _star(Offset(_size / 2 + x, 770), 52),
        10,
      );
    }
    _sakura(canvas);
  }

  void _wall(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final random = math.Random(5);
    canvas.drawRect(
      box,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF070E36), Color(0xFF14509A), Color(0xFF0B2C4C)],
          stops: [0, 0.5, 0.72],
        ).createShader(box),
    );
    canvas.drawCircle(
      const Offset(380, 330),
      430,
      Paint()
        ..color = const Color(0x552AB0F0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 120),
    );
    _distant(canvas, random);
    _street(canvas);
    _house(canvas);
    _eave(canvas);
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * _size, random.nextDouble() * 640),
        0.8 + random.nextDouble() * 1.6,
        Paint()..color = const Color(0xAAFFFFFF),
      );
    }
    canvas.drawRect(
      box,
      Paint()
        ..shader = const RadialGradient(
          radius: 0.85,
          colors: [Color(0x00000000), Color(0xAA02040C)],
          stops: [0.4, 1],
        ).createShader(box),
    );
  }

  void _distant(Canvas canvas, math.Random random) {
    for (var x = 120.0; x < 640; x += 38) {
      final height = 140 + random.nextDouble() * 260;
      final width = 44 + random.nextDouble() * 40;
      final rect = Rect.fromLTWH(x, 730 - height, width, height);
      canvas.drawRect(
        rect,
        Paint()
          ..color = Color.lerp(
            const Color(0xFF123764),
            const Color(0xFF2A6FA6),
            random.nextDouble(),
          )!.withValues(alpha: 0.75),
      );
      for (var i = 0; i < 14; i++) {
        canvas.drawRect(
          Rect.fromLTWH(
            rect.left + 6 + random.nextDouble() * (width - 16),
            rect.top + 10 + random.nextDouble() * (height - 24),
            5,
            7,
          ),
          Paint()..color = const Color(0xFFB4E6FF).withValues(alpha: 0.55),
        );
      }
    }
    const fog = Rect.fromLTWH(0, 440, _size, 330);
    canvas.drawRect(
      fog,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0x773AA0D8), Color(0x00000000)],
        ).createShader(fog),
    );
  }

  void _street(Canvas canvas) {
    const rect = Rect.fromLTWH(0, 730, _size, _size - 730);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF123150), Color(0xFF060A16)],
        ).createShader(rect),
    );
    const streaks = [
      (150.0, Color(0xFFFF9A3C)),
      (330.0, Color(0xFFFF4FA8)),
      (560.0, Color(0xFFFFB04A)),
      (700.0, Color(0xFFFF4F8A)),
      (880.0, Color(0xFFFFB04A)),
    ];
    for (final (x, color) in streaks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 20, 760, 40, 230),
          const Radius.circular(20),
        ),
        Paint()
          ..color = color.withValues(alpha: 0.32)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
      );
    }
  }

  void _roof(Canvas canvas, double left, double right, double y, double rise) {
    final path = Path()
      ..moveTo(left - 46, y - 16)
      ..quadraticBezierTo((left + right) / 2, y + 30, right + 46, y - 16)
      ..lineTo(right - 18, y - rise)
      ..lineTo(left + 18, y - rise)
      ..close();
    canvas
      ..drawPath(path, Paint()..color = const Color(0xFF160A18))
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xAA6FA8F0),
      );
  }

  void _wallTier(
    Canvas canvas,
    double left,
    double right,
    double top,
    double bottom,
  ) {
    canvas.drawRect(
      Rect.fromLTRB(left, top, right, bottom),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6A2616), Color(0xFF2E1018)],
        ).createShader(Rect.fromLTRB(left, top, right, bottom)),
    );
    for (var x = left + 14; x < right - 30; x += 46) {
      canvas.drawRect(
        Rect.fromLTWH(x, top + 14, 30, (bottom - top) - 30),
        Paint()..color = const Color(0xFFFFB04A).withValues(alpha: 0.85),
      );
    }
  }

  void _house(Canvas canvas) {
    _wallTier(canvas, 660, 1024, 500, 590);
    _roof(canvas, 660, 1024, 500, 46);
    _wallTier(canvas, 620, 1024, 590, 690);
    _roof(canvas, 620, 1024, 590, 40);
    _wallTier(canvas, 580, 1024, 690, 790);
    _roof(canvas, 580, 1024, 690, 36);
    canvas.drawRect(
      const Rect.fromLTRB(560, 790, 1024, 830),
      Paint()..color = const Color(0xFF0B0612),
    );
    for (final (x, y, r) in [
      (700.0, 610.0, 22.0),
      (800.0, 625.0, 24.0),
      (905.0, 612.0, 22.0),
      (660.0, 712.0, 24.0),
      (780.0, 726.0, 26.0),
      (900.0, 712.0, 24.0),
    ]) {
      _lantern(canvas, Offset(x, y), r);
    }
  }

  void _eave(Canvas canvas) {
    final roof = Path()
      ..moveTo(0, 60)
      ..lineTo(270, 165)
      ..lineTo(296, 168)
      ..lineTo(215, 248)
      ..lineTo(0, 430)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF1E0C12));
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(
        Offset(0, 300 + i * 22.0),
        Offset(210 - i * 14.0, 248 + i * 4.0),
        Paint()
          ..color = const Color(0xFF8A2E1C)
          ..strokeWidth = 7,
      );
    }
    canvas.drawPath(
      roof,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xAA6FA8F0),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 430, 64, 600),
      Paint()..color = const Color(0xFF0B0510),
    );
    for (final (x, y, r) in [
      (96.0, 470.0, 40.0),
      (112.0, 560.0, 28.0),
      (68.0, 640.0, 22.0),
    ]) {
      _lantern(canvas, Offset(x, y), r);
    }
  }

  void _lantern(Canvas canvas, Offset c, double radius) {
    canvas
      ..drawCircle(
        c,
        radius * 2.2,
        Paint()
          ..color = const Color(0x77FF9A3C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
      )
      ..drawOval(
        Rect.fromCenter(center: c, width: radius * 1.5, height: radius * 1.9),
        Paint()
          ..shader =
              const RadialGradient(
                colors: [Color(0xFFFFF0C0), Color(0xFFFF9A3C)],
              ).createShader(
                Rect.fromCenter(
                  center: c,
                  width: radius * 1.5,
                  height: radius * 1.9,
                ),
              ),
      );
    for (var i = -1; i <= 1; i++) {
      canvas.drawLine(
        c + Offset(i * radius * 0.35, -radius * 0.9),
        c + Offset(i * radius * 0.35, radius * 0.9),
        Paint()
          ..color = const Color(0x66A04010)
          ..strokeWidth = 2,
      );
    }
    canvas.drawRect(
      Rect.fromCenter(
        center: c.translate(0, -radius),
        width: radius * 0.8,
        height: 5,
      ),
      Paint()..color = const Color(0xFF2A0E0A),
    );
  }

  void _sakura(Canvas canvas) {
    final random = math.Random(11);
    final blooms = <Offset>[];
    void branch(
      Offset from,
      double angle,
      double length,
      double width,
      int depth,
    ) {
      final to = from + Offset(math.cos(angle), math.sin(angle)) * length;
      final bend = angle + (random.nextDouble() - 0.5) * 0.6;
      final control =
          from + Offset(math.cos(bend), math.sin(bend)) * length * 0.55;
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
      canvas
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width
            ..color = const Color(0xFF1A0A18),
        )
        ..drawPath(
          path.shift(const Offset(-1.5, -1.5)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width * 0.3
            ..color = const Color(0x88FF7BC8),
        );
      if (depth <= 2) {
        blooms.add(to);
        blooms.add(Offset.lerp(from, to, 0.5)!);
      }
      if (depth == 0) {
        return;
      }
      branch(
        to,
        angle + (random.nextDouble() - 0.5) * 0.5,
        length * 0.8,
        width * 0.7,
        depth - 1,
      );
      branch(
        to,
        angle + 0.35 + random.nextDouble() * 0.2,
        length * 0.62,
        width * 0.55,
        depth - 1,
      );
      if (depth > 2) {
        branch(
          to,
          angle - 0.4 - random.nextDouble() * 0.2,
          length * 0.6,
          width * 0.5,
          depth - 1,
        );
      }
    }

    branch(const Offset(1080, 30), math.pi - 0.1, 150, 22, 5);
    for (final center in blooms) {
      _blossom(
        canvas,
        random,
        center +
            Offset(random.nextDouble() * 16 - 8, random.nextDouble() * 16 - 8),
        13 + random.nextDouble() * 9,
      );
    }
    for (var i = 0; i < 16; i++) {
      _petal(
        canvas,
        Offset(
          380 + random.nextDouble() * 640,
          120 + random.nextDouble() * 820,
        ),
        7 + random.nextDouble() * 6,
        random.nextDouble() * math.pi,
        0.35 + random.nextDouble() * 0.4,
      );
    }
  }

  void _petal(
    Canvas canvas,
    Offset c,
    double size,
    double angle,
    double alpha,
  ) {
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(angle)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: size * 1.7, height: size),
        Paint()..color = const Color(0xFFFFC4DE).withValues(alpha: alpha),
      )
      ..restore();
  }

  void _blossom(Canvas canvas, math.Random random, Offset c, double radius) {
    canvas.drawCircle(
      c,
      radius * 1.5,
      Paint()
        ..color = const Color(0x66FF5FB8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    final turn = random.nextDouble() * math.pi;
    for (var i = 0; i < 5; i++) {
      final angle = turn + i * 2 * math.pi / 5;
      final petal =
          c + Offset(math.cos(angle), math.sin(angle)) * radius * 0.55;
      canvas
        ..save()
        ..translate(petal.dx, petal.dy)
        ..rotate(angle)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius * 1.1,
            height: radius * 0.85,
          ),
          Paint()
            ..color = Color.lerp(
              const Color(0xFFFFA6CF),
              const Color(0xFFFFEAF4),
              random.nextDouble(),
            )!,
        )
        ..restore();
    }
    canvas.drawCircle(
      c,
      radius * 0.16,
      Paint()..color = const Color(0xFFE0407F),
    );
  }

  Path _frame() {
    const rect = Rect.fromLTRB(232, 150, 792, 860);
    const cut = 95.0;
    return Path()
      ..moveTo(rect.left + cut, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom - cut)
      ..lineTo(rect.right - cut, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top + cut)
      ..close();
  }

  Path _question(Offset c, double s) {
    final top = Offset(c.dx, c.dy - s * 0.05);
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
        c.dx,
        top.dy + s * 0.5,
        c.dx,
        top.dy + s * 0.78,
      );
  }

  Path _star(Offset c, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = Offset(
        c.dx + r * math.cos(angle),
        c.dy + r * math.sin(angle),
      );
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void main() {
  test('renders the app icon', () async {
    final recorder = ui.PictureRecorder();
    const _Icon().paint(Canvas(recorder), const Size(_size, _size));
    final image = await recorder.endRecording().toImage(1024, 1024);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('assets/icon/app_icon.png').writeAsBytesSync(
      bytes!.buffer.asUint8List(),
    );
  });
}
