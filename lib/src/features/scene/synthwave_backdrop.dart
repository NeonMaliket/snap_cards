import 'dart:ui' as ui;

import 'package:flutter_scene/scene.dart' as fs;
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';

@Component()
class SynthwaveBackdrop implements SceneCustomizer {
  SynthwaveBackdrop(@Value('asset:assets/img/city/facades.jpg') this._facades);

  final Resource _facades;

  @override
  Future<void> customize(fs.Scene scene) async {
    final sky = await fs.loadFmatSky('assets/materials/synthwave.fmat');
    final codec = await ui.instantiateImageCodec(await _facades.readAsBytes());
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    final facades = await fs.Texture2D.fromImage(image);
    sky.parameters.setTexture(
      'facades',
      facades.gpuTexture,
      sampler: facades.sampledSampler,
    );
    scene
      ..skybox = fs.Skybox(sky)
      ..add(fs.Node()..addComponent(_Clock(sky.parameters)));
  }
}

class _Clock extends fs.Component {
  _Clock(this.parameters);

  final fs.MaterialParameters parameters;
  double _time = 0;

  @override
  void update(double deltaSeconds) =>
      parameters.setFloat('time', _time += deltaSeconds);
}
