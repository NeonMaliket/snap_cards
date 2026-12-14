import 'package:flutter_scene/scene.dart' as fs;
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';

@Order(5)
@Component()
class SceneGrade implements SceneCustomizer {
  static const _contrast = 0.86;

  @override
  Future<void> customize(fs.Scene scene) async {
    scene.postProcess.colorGrading
      ..enabled = true
      ..contrast = _contrast;
  }
}
