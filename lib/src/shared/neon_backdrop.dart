import 'dart:math' show pi;

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart'
    show Geometry, PlaneGeometry, SceneNode;
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

class NeonBackdrop extends StatelessWidget {
  const NeonBackdrop({
    super.key,
    required this.name,
    required this.neon,
    required this.bright,
    required this.lit,
    required this.placeholder,
    required this.child,
  });

  static const margin = 24.0;

  final String name;
  final Color neon;
  final bool bright;
  final double lit;
  final Widget placeholder;
  final Widget child;

  @override
  Widget build(BuildContext context) => SceneBackdrop(
    name: name,
    margin: margin,
    maxFrameRate: 15,
    placeholder: placeholder,
    scene: (context, surface) => [
      _Neon(
        surface,
        neon: neon,
        bright: bright,
        lit: lit,
        seed: (name.hashCode % 1000) / 1000,
      ),
    ],
    child: child,
  );
}

class _Neon extends StatefulWidget {
  const _Neon(
    this.surface, {
    required this.neon,
    required this.bright,
    required this.lit,
    required this.seed,
  });

  final SceneSurface surface;
  final Color neon;
  final bool bright;
  final double lit;
  final double seed;

  @override
  State<_Neon> createState() => _NeonState();
}

class _NeonState extends State<_Neon> {
  static final _facing = vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), pi / 2);

  late Geometry _plane = _build();

  vm.Vector2 get _pixels => vm.Vector2(
    widget.surface.size.width + 2 * NeonBackdrop.margin,
    widget.surface.size.height + 2 * NeonBackdrop.margin,
  );

  Geometry _build() {
    final pixels = _pixels / widget.surface.pixelsPerUnit;
    return PlaneGeometry(width: pixels.x, depth: pixels.y);
  }

  @override
  void didUpdateWidget(_Neon old) {
    super.didUpdateWidget(old);
    if (old.surface != widget.surface) {
      _plane = _build();
    }
  }

  SpringSceneMesh _layer(double layer, double z) => SpringSceneMesh(
    material: 'neon',
    geometry: _plane,
    rotation: _facing,
    position: vm.Vector3(0, 0, z),
    parameters: (p) => p
      ..setColor('neon', widget.neon)
      ..setVec2('size', _pixels)
      ..setFloat('margin', NeonBackdrop.margin)
      ..setFloat('power', widget.bright ? 1.0 : 0.65)
      ..setFloat('lit', widget.lit)
      ..setFloat('layer', layer)
      ..setFloat('seed', widget.seed),
    everyFrame: (p, elapsed) =>
        p.setFloat('time', elapsed.inMicroseconds / 1e6),
  );

  @override
  Widget build(BuildContext context) => SceneNode(
    children: [_layer(0, 0), _layer(1, 0.002)],
  );
}
