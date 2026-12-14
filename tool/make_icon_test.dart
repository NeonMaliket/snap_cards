import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;
const _horizon = 600.0;
const _focal = 640.0;
const _center = _size / 2;
const _ground = -1.0;
const _road = 1.6;
const _yellow = Color(0xFFFFD21F);
const _green = Color(0xFF3DFF8A);
const _amber = Color(0xFFFFA040);
const _grid = Color(0xFFFF4FCF);

Offset _project(double x, double y, double z) =>
    Offset(_center + _focal * x / z, _horizon - _focal * y / z);

Paint _line(Color color, double width, {double blur = 0}) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  if (blur > 0) {
    paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
  }
  return paint;
}

void _glow(Canvas canvas, Path path, Color color, double width, double alpha) {
  canvas
    ..drawPath(
      path,
      _line(color.withValues(alpha: 0.45 * alpha), width * 4, blur: width * 3),
    )
    ..drawPath(path, _line(color.withValues(alpha: alpha), width))
    ..drawPath(
      path,
      _line(
        Color.lerp(color, const Color(0xFFFFFFFF), 0.6)!.withValues(
          alpha: alpha,
        ),
        width * 0.35,
      ),
    );
}

class _SynthwaveIcon {
  const _SynthwaveIcon();

  void paint(Canvas canvas) {
    _sky(canvas);
    _stars(canvas);
    _sun(canvas);
    _city(canvas);
    _floor(canvas);
    _relief(canvas);
    _roadway(canvas);
    _palm(canvas);
    _vignette(canvas);
  }

  void _sky(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _size, _horizon),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, _horizon),
          const [Color(0xFF1C0838), Color(0xFF5A1A78), Color(0xFFC0389E)],
          const [0, 0.55, 1],
        ),
    );
  }

  void _stars(Canvas canvas) {
    final random = math.Random(7);
    for (var i = 0; i < 70; i++) {
      final point = Offset(
        random.nextDouble() * _size,
        random.nextDouble() * _horizon * 0.6,
      );
      canvas.drawCircle(
        point,
        0.8 + random.nextDouble() * 1.8,
        Paint()
          ..color = const Color(
            0xFFFFFFFF,
          ).withValues(alpha: 0.3 + random.nextDouble() * 0.6),
      );
    }
  }

  void _sun(Canvas canvas) {
    const center = Offset(_center, _horizon - 120);
    const radius = 215.0;
    canvas
      ..drawCircle(
        center,
        radius * 1.35,
        Paint()
          ..color = const Color(0x66FF5FA8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 90),
      )
      ..saveLayer(Rect.fromCircle(center: center, radius: radius), Paint())
      ..drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.linear(
            center - const Offset(0, radius),
            center + const Offset(0, radius),
            const [Color(0xFFFFF07A), Color(0xFFFFB347), Color(0xFFFF4F9A)],
            const [0, 0.5, 1],
          ),
      );
    for (var i = 0; i < 7; i++) {
      final y = center.dy + 10 + i * 30.0;
      final gap = 3.0 + i * 2.6;
      canvas.drawRect(
        Rect.fromLTWH(center.dx - radius, y, radius * 2, gap),
        Paint()..blendMode = BlendMode.clear,
      );
    }
    canvas.restore();
  }

  void _city(Canvas canvas) {
    final random = math.Random(21);
    var x = -10.0;
    while (x < _size + 10) {
      final width = 26 + random.nextDouble() * 48;
      final height =
          40 +
          random.nextDouble() * 120 * (1 - (x - _center).abs() / _size * 0.8);
      final rect = Rect.fromLTWH(x, _horizon - height, width - 3, height);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            const [Color(0xFF5B2380), Color(0xFF341150)],
          ),
      );
      for (var wy = rect.top + 8; wy < rect.bottom - 6; wy += 11) {
        for (var wx = rect.left + 5; wx < rect.right - 5; wx += 9) {
          if (random.nextDouble() < 0.22) {
            canvas.drawRect(
              Rect.fromLTWH(wx, wy, 4, 5),
              Paint()
                ..color =
                    (random.nextBool()
                            ? const Color(0xFFFF8AD8)
                            : const Color(0xFF7FE8FF))
                        .withValues(alpha: 0.75),
            );
          }
        }
      }
      if (random.nextDouble() < 0.3) {
        canvas.drawLine(
          rect.topCenter,
          rect.topCenter - Offset(0, 14 + random.nextDouble() * 20),
          _line(const Color(0xFF5B2380), 2),
        );
      }
      x += width;
    }
    canvas.drawRect(
      const Rect.fromLTWH(0, _horizon - 40, _size, 40),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, _horizon - 40),
          const Offset(0, _horizon),
          const [Color(0x00FF6FB0), Color(0x88FF6FB0)],
        ),
    );
  }

  void _floor(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, _horizon, _size, _size - _horizon),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, _horizon),
          const Offset(0, _size),
          const [Color(0xFF7A2A86), Color(0xFF3A0D4E), Color(0xFF22072F)],
          const [0, 0.35, 1],
        ),
    );
    for (var k = -14; k <= 14; k++) {
      final x = k * 2.2;
      if (x.abs() <= _road) {
        continue;
      }
      canvas.drawLine(
        _project(x, _ground, 1.2),
        _project(x, _ground, 200),
        _line(_grid.withValues(alpha: 0.28), 1.6),
      );
    }
    for (var z = 1.4; z < 90; z *= 1.32) {
      canvas.drawLine(
        _project(-60, _ground, z),
        _project(60, _ground, z),
        _line(_grid.withValues(alpha: 0.3 * (1 - z / 90)), 1.6),
      );
    }
  }

  double _height(double x, double z, double phase) {
    final t = ((x.abs() - 4.2) / 13).clamp(0.0, 1.0);
    final smooth = t * t * (3 - 2 * t);
    final rise = 0.1 + 5.2 * math.pow(smooth, 1.2);
    final noise =
        0.5 +
        0.5 *
            (0.6 * math.sin(z * 0.32 + x * 0.35 + phase) +
                0.4 * math.sin(z * 0.71 - x * 0.5 + phase * 2));
    return rise * (0.35 + 0.65 * noise);
  }

  void _relief(Canvas canvas) {
    const hex = 1.15;
    final step = math.sqrt(3) * hex;
    final cells = <(double, double, double)>[];
    for (final side in [-1.0, 1.0]) {
      for (var column = 0; column < 12; column++) {
        final x = side * (4.6 + column * 1.5 * hex);
        for (var row = 0; row < 40; row++) {
          final z = 2.0 + (row + (column.isOdd ? 0.5 : 0)) * step;
          cells.add((x, z, side));
        }
      }
    }
    cells.sort((a, b) => b.$2.compareTo(a.$2));
    for (final (cx, cz, side) in cells) {
      final phase = side > 0 ? 0.0 : 2.1;
      final fade = (1 - cz / 72).clamp(0.0, 1.0);
      if (fade <= 0) {
        continue;
      }
      final path = Path();
      for (var k = 0; k <= 6; k++) {
        final angle = k * math.pi / 3;
        final x = cx + math.cos(angle) * hex * 0.94;
        final z = cz + math.sin(angle) * hex * 0.94;
        final point = _project(x, _ground + _height(x, z, phase), z);
        k == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()..color = const Color(0xFF2A0A3C).withValues(alpha: 0.55 * fade),
      );
      _glow(canvas, path, _yellow, 1.3 + 2.2 * (1 - cz / 72), 0.75 * fade);
    }
  }

  void _roadway(Canvas canvas) {
    final left = _project(-_road, _ground, 1.0);
    final right = _project(_road, _ground, 1.0);
    final far = _project(0, _ground, 400);
    final road = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(far.dx - 1, far.dy)
      ..lineTo(far.dx + 1, far.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(
      road,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, _horizon),
          const Offset(0, _size),
          const [Color(0xFFFF9AD0), Color(0xFF7A2286), Color(0xFF3E0C52)],
          const [0, 0.3, 1],
        ),
    );
    canvas.drawCircle(
      const Offset(_center, _horizon + 70),
      150,
      Paint()
        ..color = const Color(0x55FFB0D8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70),
    );
    for (final side in [-1.0, 1.0]) {
      final edge = Path()
        ..moveTo(_project(side * _road, _ground, 1.0).dx, _size + 40)
        ..lineTo(far.dx, far.dy);
      _glow(canvas, edge, _amber, 5, 1);
    }
    for (var z = 1.6; z < 60; z *= 1.55) {
      final dash = Path()
        ..moveTo(_project(0, _ground, z).dx, _project(0, _ground, z).dy)
        ..lineTo(
          _project(0, _ground, z * 1.22).dx,
          _project(0, _ground, z * 1.22).dy,
        );
      _glow(canvas, dash, const Color(0xFFFFE0A0), 4 * 2.2 / z + 1, 0.9);
    }
  }

  void _palm(Canvas canvas) {
    const crown = Offset(190, 300);
    const base = Offset(40, 1060);
    const bend = Offset(230, 700);
    Offset along(double t) {
      final u = 1 - t;
      return base * (u * u) + bend * (2 * u * t) + crown * (t * t);
    }

    final rings = <(Offset, Offset)>[];
    for (var i = 0; i <= 16; i++) {
      final t = i / 16;
      final p = along(t);
      final direction =
          along(math.min(1, t + 0.01)) - along(math.max(0, t - 0.01));
      final normal = Offset(-direction.dy, direction.dx) / direction.distance;
      final width = 46 - 26 * t;
      rings.add((p + normal * width, p - normal * width));
    }
    final trunk = Path()..moveTo(rings.first.$1.dx, rings.first.$1.dy);
    for (final (a, _) in rings) {
      trunk.lineTo(a.dx, a.dy);
    }
    for (final (_, b) in rings.reversed) {
      trunk.lineTo(b.dx, b.dy);
    }
    trunk.close();
    canvas.drawPath(trunk, Paint()..color = _green.withValues(alpha: 0.16));
    _glow(canvas, trunk, _green, 3, 0.9);
    for (final (a, b) in rings) {
      _glow(
        canvas,
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy),
        _green,
        2,
        0.55,
      );
    }

    const fronds = [
      (-2.9, 300.0, 0.7),
      (-2.3, 330.0, 0.45),
      (-1.6, 250.0, 0.25),
      (-0.95, 330.0, 0.4),
      (-0.35, 400.0, 0.6),
      (0.2, 380.0, 0.85),
      (2.4, 240.0, 1.0),
    ];
    for (final (angle, length, droop) in fronds) {
      _frond(canvas, crown, angle, length, droop);
    }
  }

  void _frond(
    Canvas canvas,
    Offset crown,
    double angle,
    double length,
    double droop,
  ) {
    final direction = Offset(math.cos(angle), math.sin(angle));
    final tip = crown + direction * length + Offset(0, length * droop * 0.9);
    final control =
        crown + direction * length * 0.55 - Offset(0, length * 0.18);
    Offset rib(double t) {
      final u = 1 - t;
      return crown * (u * u) + control * (2 * u * t) + tip * (t * t);
    }

    const segments = 9;
    final upper = <Offset>[];
    final lower = <Offset>[];
    final middle = <Offset>[];
    for (var i = 0; i <= segments; i++) {
      final t = i / segments;
      final p = rib(t);
      final d = rib(math.min(1, t + 0.01)) - rib(math.max(0, t - 0.01));
      final normal = Offset(-d.dy, d.dx) / d.distance;
      final width =
          length *
          0.2 *
          math.pow(math.sin(math.pi * math.min(t * 1.08, 1)), 0.7);
      middle.add(p);
      upper.add(p + normal * width);
      lower.add(p - normal * width * 0.8);
    }
    final leaf = Path()..moveTo(middle.first.dx, middle.first.dy);
    for (final point in upper) {
      leaf.lineTo(point.dx, point.dy);
    }
    for (final point in lower.reversed) {
      leaf.lineTo(point.dx, point.dy);
    }
    leaf.close();
    canvas.drawPath(leaf, Paint()..color = _green.withValues(alpha: 0.14));
    _glow(canvas, leaf, _green, 2.6, 0.95);
    final ribPath = Path()..moveTo(middle.first.dx, middle.first.dy);
    for (final point in middle) {
      ribPath.lineTo(point.dx, point.dy);
    }
    _glow(canvas, ribPath, _green, 2.2, 0.85);
    for (var i = 1; i < segments; i++) {
      final facets = Path()
        ..moveTo(upper[i].dx, upper[i].dy)
        ..lineTo(middle[i + 1].dx, middle[i + 1].dy)
        ..lineTo(lower[i].dx, lower[i].dy);
      _glow(canvas, facets, _green, 1.4, 0.55);
    }
  }

  void _vignette(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _size, _size),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(_center, _center),
          _size * 0.75,
          const [Color(0x00000000), Color(0x66000000)],
          const [0.6, 1],
        ),
    );
  }
}

void main() {
  test('renders the app icon', () async {
    final recorder = ui.PictureRecorder();
    const _SynthwaveIcon().paint(Canvas(recorder));
    final image = await recorder.endRecording().toImage(1024, 1024);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(
      'assets/icon/app_icon.png',
    ).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
