import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:snap_cards/src/features/ai/local_generation.dart';
import 'package:snap_cards/src/features/scene/scene_quality.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

@Component()
class SwayingScene implements FlutterAppCustomizer, Ordered {
  SwayingScene(this._scenes, this._quality, this._generation);

  static const _rise = 0.014;
  static const _pace = 0.25;

  final ObjectProvider<ApplicationScene> _scenes;
  final SceneQuality _quality;
  final LocalGeneration _generation;

  @override
  int get order => 0;

  @override
  void customize(FlutterAppSettings app) {
    final scene = _scenes.getIfAvailable();
    if (scene == null) {
      return;
    }
    final inner = app.builder;
    app.builder = (context, child) {
      final content = inner == null ? child : inner(context, child);
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                listenableOf(_quality),
                listenableOf(_generation),
              ]),
              builder: (context, _) => SpringSceneView(
                name: 'application',
                maxFrameRate: _quality.level.frameRate,
                pixelRatio: _quality.level.pixelRatio,
                cameraBuilder: (elapsed) => _camera(scene, elapsed),
              ),
            ),
          ),
          ?content,
        ],
      );
    };
  }

  fs.Camera _camera(ApplicationScene scene, Duration elapsed) {
    final base = scene.camera;
    if (base is! fs.PerspectiveCamera) {
      return base;
    }
    final lift = _rise * sin(elapsed.inMicroseconds / 1e6 * _pace);
    return fs.PerspectiveCamera(
      fovRadiansY: base.fovRadiansY,
      position: base.position,
      target: base.target + vm.Vector3(0, lift, 0),
      up: base.up,
      fovNear: base.fovNear,
      fovFar: base.fovFar,
    );
  }
}
