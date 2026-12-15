import 'dart:math';

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as fs;
import 'package:snap_cards/src/features/scene/road_drive.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

@Order(4)
@Component()
class RoadPalms implements SceneCustomizer {
  RoadPalms(this._models, this._materials);

  static const _count = 8;
  static const _spacing = 9.0;
  static const _offset = 6.0;
  static const _side = 3.2;
  static const _ground = -1.0;
  static const _kinds = 3;
  static const _size = 0.8;
  static const _sides = [1.0, -1.0, 1.0, -1.0, 1.0, -1.0, -1.0, 1.0];
  static const _glow = Color(0xFF3DFF8A);

  final ObjectProvider<SceneModels> _models;
  final ObjectProvider<SceneMaterials> _materials;
  final _random = Random();

  @override
  Future<void> customize(fs.Scene scene) async {
    final models = _models.getObject();
    final templates = [
      for (var kind = 1; kind <= _kinds; kind++)
        await models['palm$kind'].load(),
    ];
    final order = [for (var i = 0; i < _count; i++) i % _kinds]
      ..shuffle(_random);
    for (var i = 0; i < _count; i++) {
      var yaw = _random.nextDouble() * 2 * pi;
      var size = _grow();
      final seed = _random.nextDouble();
      final surface = await _materials.getObject()['palm'].create();
      final edges = await _materials.getObject()['palm'].create();
      final surfaceParameters = surface.parameters
        ..setColor('tint', _glow)
        ..setFloat('seed', seed)
        ..setFloat('body', 0.28);
      final edgeParameters = edges.parameters
        ..setColor('tint', _glow)
        ..setFloat('seed', seed)
        ..setFloat('body', 0.95);
      final palm = templates[order[i]].clone();
      for (final node in palm.meshNodes) {
        final mesh = node.mesh;
        if (mesh == null) {
          continue;
        }
        node.mesh = fs.Mesh.primitives(
          primitives: [
            for (final primitive in mesh.primitives)
              fs.MeshPrimitive(
                primitive.geometry,
                node.name == 'lines' ? edges : surface,
              ),
          ],
        );
      }
      var time = 0.0;
      void animate(double fade, double deltaSeconds) {
        time += deltaSeconds;
        palm.localTransform = _place(yaw, size);
        for (final parameters in [surfaceParameters, edgeParameters]) {
          parameters
            ..setFloat('fade', fade)
            ..setFloat('time', time);
        }
      }

      animate(1, 0);
      scene.add(
        fs.Node(
            localTransform: vm.Matrix4.translation(
              vm.Vector3(_sides[i] * _side, 0, _offset + i * _spacing),
            ),
          )
          ..add(palm)
          ..addComponent(
            RoadDrive(
              loop: _count * _spacing,
              onFrame: animate,
              onLoop: () {
                yaw = _random.nextDouble() * 2 * pi;
                size = _grow();
              },
            ),
          ),
      );
    }
  }

  double _grow() => 0.9 + 0.25 * _random.nextDouble();

  vm.Matrix4 _place(double yaw, double grow) => vm.Matrix4.compose(
    vm.Vector3(0, _ground, 0),
    vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), yaw),
    vm.Vector3.all(_size * grow),
  );
}
