import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as fs;
import 'package:snap_cards/src/features/scene/road_drive.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

@Order(6)
@Component()
class RoadRidges implements SceneCustomizer {
  RoadRidges(this._materials);

  static const _segments = 6;
  static const _rows = 8;
  static const _columns = 9;
  static const _hex = 1.0;
  static const _fill = 0.94;
  static const _inner = 9.0;
  static const _height = 6.5;
  static const _ground = -1.0;
  static const _glow = Color(0xFFFFD21F);

  static final _step = sqrt(3) * _hex;
  static final _length = _rows * _step;
  static final _loop = _segments * _length;

  final ObjectProvider<SceneMaterials> _materials;

  @override
  Future<void> customize(fs.Scene scene) async {
    final right = _build(0);
    final left = _build(1);
    for (var i = 0; i < _segments; i++) {
      final rightMaterial = await _materials.getObject()['ridge'].create();
      final leftMaterial = await _materials.getObject()['ridge'].create();
      final rightParameters = rightMaterial.parameters..setColor('tint', _glow);
      final leftParameters = leftMaterial.parameters..setColor('tint', _glow);
      var z = -2 + (i + 1) * _length;
      var time = 0.0;
      scene.add(
        fs.Node(
            localTransform: vm.Matrix4.translation(vm.Vector3(0, 0, z)),
          )
          ..add(
            fs.Node(
              mesh: fs.Mesh(right, rightMaterial),
              localTransform: vm.Matrix4.translation(
                vm.Vector3(0, _ground, -_length),
              ),
            ),
          )
          ..add(
            fs.Node(
              mesh: fs.Mesh(left, leftMaterial),
              localTransform: vm.Matrix4.compose(
                vm.Vector3(0, _ground, 0),
                vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), pi),
                vm.Vector3.all(1),
              ),
            ),
          )
          ..addComponent(
            RoadDrive(
              loop: _loop,
              onFrame: (fade, deltaSeconds) {
                z -= RoadDrive.speed * deltaSeconds;
                if (z < -2) {
                  z += _loop;
                }
                time += deltaSeconds;
                final far = _fadeAt(z);
                final near = _fadeAt(z - _length);
                rightParameters
                  ..setFloat('start', near)
                  ..setFloat('end', far)
                  ..setFloat('time', time);
                leftParameters
                  ..setFloat('start', far)
                  ..setFloat('end', near)
                  ..setFloat('time', time);
              },
            ),
          ),
      );
    }
  }

  static double _fadeAt(double z) =>
      1 - ((z - _loop * 0.6) / (_loop * 0.4)).clamp(0.0, 1.0);

  fs.MeshGeometry _build(int variant) {
    final phase = variant * 2.1;
    final span = _columns * 1.5 * _hex;

    double height(double x, double z) {
      final t = ((x - _inner) / span).clamp(0.0, 1.0);
      final smooth = t * t * (3 - 2 * t);
      final rise = 0.15 + _height * pow(smooth, 1.3);
      final around = 2 * pi * z / _length;
      final noise =
          0.5 +
          0.5 *
              (0.6 * sin(around + x * 0.35 + phase) +
                  0.4 * sin(2 * around - x * 0.5 + 2 * phase));
      return rise * (0.35 + 0.65 * noise);
    }

    final points = <double>[];
    final normals = <double>[];
    final colors = <double>[];

    void face(vm.Vector3 center, vm.Vector3 a, vm.Vector3 b) {
      final normal = (a - center).cross(b - center)..normalize();
      if (normal.y < 0) {
        normal.scale(-1);
      }
      final corners = [(center, 1.0), (a, 0.0), (b, 0.0)];
      for (final (point, edge) in corners) {
        points.addAll([point.x, point.y, point.z]);
        normals.addAll([normal.x, normal.y, normal.z]);
        colors.addAll([edge, point.z / _length, 1, 1]);
      }
    }

    vm.Vector3 at(double x, double z) => vm.Vector3(x, height(x, z), z);

    for (var column = 0; column < _columns; column++) {
      final cx = _inner + column * 1.5 * _hex;
      final shift = column.isOdd ? 0.5 : 0.0;
      for (var row = 0; row < _rows; row++) {
        final cz = (row + shift) * _step;
        final center = at(cx, cz);
        for (var k = 0; k < 6; k++) {
          final a0 = k * pi / 3;
          final a1 = (k + 1) * pi / 3;
          face(
            center,
            at(cx + cos(a0) * _hex * _fill, cz + sin(a0) * _hex * _fill),
            at(cx + cos(a1) * _hex * _fill, cz + sin(a1) * _hex * _fill),
          );
        }
      }
    }
    return fs.MeshGeometry.fromArrays(
      positions: Float32List.fromList(points),
      normals: Float32List.fromList(normals),
      colors: Float32List.fromList(colors),
    );
  }
}
