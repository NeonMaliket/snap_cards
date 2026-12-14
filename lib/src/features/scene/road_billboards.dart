import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:snap_cards/src/features/scene/road_drive.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

@Order(2)
@Component()
class RoadBillboards implements SceneCustomizer {
  RoadBillboards(this._resources, this._materials);

  static const _count = 6;
  static const _spacing = 12.0;
  static const _neons = [Color(0xFF2EE6FF), Color(0xFFFF3DCB)];

  final ResourcePatternResolver _resources;
  final ObjectProvider<SceneMaterials> _materials;
  final _random = Random();

  @override
  Future<void> customize(fs.Scene scene) async {
    final pictures = _resources.getResources('asset:assets/img/billboards/*');
    final faces = [
      for (final (index, picture) in pictures.indexed)
        await _face(picture, _neons[index % _neons.length]),
    ];
    if (faces.isEmpty) {
      return;
    }
    final panel = fs.PlaneGeometry(width: 2.0, depth: 1.0);
    final pole = fs.CuboidGeometry(vm.Vector3(0.05, 0.9, 0.05));
    for (var i = 0; i < _count; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      final neon = _neons[i % _neons.length];
      final material = await _materials.getObject()['hologram'].create();
      final parameters = material.parameters
        ..setColor('tint', neon)
        ..setFloat('seed', _random.nextDouble());
      _show(parameters, _pick(faces));
      final tube = await _materials.getObject()['pole'].create();
      final glow = tube.parameters
        ..setColor('tint', neon)
        ..setFloat('seed', _random.nextDouble());
      final stand = fs.Node(
        mesh: fs.Mesh(pole, tube),
        localTransform: vm.Matrix4.translation(vm.Vector3(0, -0.55, 0)),
      );
      var time = 0.0;
      scene.add(
        fs.Node(
            localTransform: vm.Matrix4.translation(
              vm.Vector3(side * 2.5, 0, (i + 1) * _spacing),
            ),
          )
          ..add(
            fs.Node(
              mesh: fs.Mesh(panel, material),
              localTransform: vm.Matrix4.compose(
                vm.Vector3(0, 0.4, 0),
                vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), side * 0.6) *
                    vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), pi / 2),
                vm.Vector3.all(1),
              ),
            ),
          )
          ..add(stand)
          ..addComponent(
            RoadDrive(
              loop: _count * _spacing,
              onFrame: (fade, deltaSeconds) {
                parameters
                  ..setFloat('fade', fade)
                  ..setFloat('time', time += deltaSeconds);
                glow
                  ..setFloat('fade', fade)
                  ..setFloat('time', time);
              },
              onLoop: () => _show(parameters, _pick(faces)),
            ),
          ),
      );
    }
  }

  void _show(fs.MaterialParameters parameters, fs.Texture2D face) =>
      parameters.setTexture(
        'picture',
        face.gpuTexture,
        sampler: face.sampledSampler,
      );

  fs.Texture2D _pick(List<fs.Texture2D> faces) =>
      faces[_random.nextInt(faces.length)];

  Future<fs.Texture2D> _face(Resource picture, Color neon) async {
    const size = Size(1024, 512);
    final codec = await ui.instantiateImageCodec(await picture.readAsBytes());
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    final source =
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
    final fitted = applyBoxFit(BoxFit.cover, source.size, size);
    final frame = Path()
      ..moveTo(40, 20)
      ..lineTo(size.width - 20, 20)
      ..lineTo(size.width - 20, size.height - 60)
      ..lineTo(size.width - 60, size.height - 20)
      ..lineTo(20, size.height - 20)
      ..lineTo(20, 40)
      ..close();
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..save()
      ..clipPath(frame)
      ..drawImageRect(
        image,
        Alignment.center.inscribe(fitted.source, source),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore()
      ..drawPath(
        frame,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..color = neon.withValues(alpha: 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      )
      ..drawPath(
        frame,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = neon,
      );
    image.dispose();
    final face = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    return fs.Texture2D.fromImage(face);
  }
}
