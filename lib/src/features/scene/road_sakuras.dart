import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as fs;
import 'package:snap_cards/src/features/scene/road_drive.dart';
import 'package:snap_cards/src/features/scene/sakura_atlas.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

@Order(3)
@Component()
class RoadSakuras implements SceneCustomizer {
  RoadSakuras(this._models, this._materials, this._atlas);

  static const _count = 8;
  static const _spacing = 9.0;
  static const _offset = 1.5;
  static const _side = 5.0;
  static const _ground = -1.0;
  static const _kinds = 5;
  static const _size = 0.85;
  static const _perCrown = 38;
  static const _bark = Color(0xFFB04DFF);
  static const _edge = Color(0xFFFF66DD);
  static const _blush = Color(0xFFFF8AE0);
  static const _pale = Color(0xFFFFE6F8);

  final ObjectProvider<SceneModels> _models;
  final ObjectProvider<SceneMaterials> _materials;
  final SakuraAtlas _atlas;
  final _random = Random();

  @override
  Future<void> customize(fs.Scene scene) async {
    final models = _models.getObject();
    final templates = [
      for (var kind = 1; kind <= _kinds; kind++)
        await models['sakura$kind'].load(),
    ];
    final texture = await _atlas.create();
    final material = fs.SpriteMaterial(colorTexture: texture)
      ..blendMode = fs.SpriteBlendMode.additive
      ..cameraNearFade = 1.5;
    final order = [for (var i = 0; i < _count; i++) i % _kinds]
      ..shuffle(_random);
    for (var i = 0; i < _count; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      var yaw = _random.nextDouble() * 2 * pi;
      var size = _grow();
      final tree = templates[order[i]].clone();
      final seed = _random.nextDouble();
      final surface = await _materials.getObject()['palm'].create();
      final edges = await _materials.getObject()['palm'].create();
      final wood = [
        surface.parameters
          ..setColor('tint', _bark)
          ..setFloat('seed', seed)
          ..setFloat('body', 0.3),
        edges.parameters
          ..setColor('tint', _edge)
          ..setFloat('seed', seed)
          ..setFloat('body', 0.95),
      ];
      for (final node in tree.meshNodes) {
        final mesh = node.mesh;
        if (mesh == null) {
          continue;
        }
        final bright = node.name == 'rails' || node.name == 'twigs';
        node.mesh = fs.Mesh.primitives(
          primitives: [
            for (final primitive in mesh.primitives)
              fs.MeshPrimitive(primitive.geometry, bright ? edges : surface),
          ],
        );
      }
      final blossoms = _blossoms(tree);
      tree.add(fs.Node(mesh: fs.Mesh(blossoms.geometry, material)));
      var time = 0.0;
      void animate(double fade, double deltaSeconds) {
        time += deltaSeconds;
        tree.localTransform = _place(yaw, size);
        for (final parameters in wood) {
          parameters
            ..setFloat('fade', fade)
            ..setFloat('time', time);
        }
        blossoms.twinkle(time, fade);
      }

      animate(1, 0);
      scene.add(
        fs.Node(
            localTransform: vm.Matrix4.translation(
              vm.Vector3(side * _side, 0, _offset + i * _spacing),
            ),
          )
          ..add(tree)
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

  double _grow() => 0.8 + 0.3 * _random.nextDouble();

  vm.Matrix4 _place(double yaw, double grow) => vm.Matrix4.compose(
    vm.Vector3(0, _ground, 0),
    vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), yaw),
    vm.Vector3.all(_size * grow),
  );

  _Blossoms _blossoms(fs.Node tree) {
    final crowns = [
      for (final node in tree.children)
        if (node.name == 'crown') node,
    ];
    final total = crowns.length * _perCrown;
    final geometry = fs.BillboardGeometry(capacity: total)
      ..flipbookColumns = SakuraAtlas.frames;
    final blush = _blush.linearWithAlpha;
    final pale = _pale.linearWithAlpha;
    final base = Float32List(total * 3);
    final phase = Float32List(total);
    final speed = Float32List(total);
    var index = 0;
    for (final crown in crowns) {
      final center = crown.localTransform.getTranslation();
      final radius = crown.localTransform.getMaxScaleOnAxis();
      for (var n = 0; n < _perCrown; n++) {
        final theta = _random.nextDouble() * 2 * pi;
        final z = _random.nextDouble() * 2 - 1;
        final rho = sqrt(1 - z * z);
        final reach = radius * (0.3 + 0.7 * _random.nextDouble());
        final colour = _random.nextDouble() < 0.3 ? pale : blush;
        base[index * 3] = colour.x;
        base[index * 3 + 1] = colour.y;
        base[index * 3 + 2] = colour.z;
        phase[index] = _random.nextDouble() * 2 * pi;
        speed[index] = 1.5 + 4 * _random.nextDouble();
        final length = 0.14 + 0.1 * _random.nextDouble();
        geometry.setInstance(
          index,
          center: vm.Vector3(
            center.x + reach * rho * cos(theta),
            center.y + reach * z * 0.8,
            center.z + reach * rho * sin(theta),
          ),
          width: length,
          height: length,
          rotation: _random.nextDouble() * 2 * pi,
          frame: _random.nextInt(SakuraAtlas.frames).toDouble(),
        );
        index++;
      }
    }
    geometry.commit(total);
    return _Blossoms(geometry, base, phase, speed);
  }
}

class _Blossoms {
  _Blossoms(this.geometry, this._base, this._phase, this._speed);

  final fs.BillboardGeometry geometry;
  final Float32List _base;
  final Float32List _phase;
  final Float32List _speed;

  void twinkle(double time, double fade) {
    final data = geometry.instanceData;
    for (var i = 0; i < geometry.instanceCount; i++) {
      final level =
          fade *
          (0.25 + 0.75 * (0.5 + 0.5 * sin(time * _speed[i] + _phase[i])));
      final o = i * fs.BillboardGeometry.floatsPerInstance;
      data[o + 6] = _base[i * 3] * level;
      data[o + 7] = _base[i * 3 + 1] * level;
      data[o + 8] = _base[i * 3 + 2] * level;
    }
  }
}
