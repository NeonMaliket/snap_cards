import 'package:flutter_scene/scene.dart' as fs;
import 'package:vector_math/vector_math.dart' as vm;

class RoadDrive extends fs.Component {
  RoadDrive({required this.loop, this.onFrame, this.onLoop});

  static const speed = 3.0;

  final double loop;
  final void Function(double fade, double deltaSeconds)? onFrame;
  final void Function()? onLoop;

  @override
  void update(double deltaSeconds) {
    final place = node.localTransform.getTranslation();
    var z = place.z - speed * deltaSeconds;
    if (z < -2) {
      z += loop;
      onLoop?.call();
    }
    onFrame?.call(
      1 - ((z - loop * 0.6) / (loop * 0.4)).clamp(0.0, 1.0),
      deltaSeconds,
    );
    node.localTransform = vm.Matrix4.translation(
      vm.Vector3(place.x, place.y, z),
    );
  }
}
