import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@ConfigurationProperties('snap-cards.scene')
final class SceneQualityProperties {
  const SceneQualityProperties({
    this.full = const SceneLevelProperties(frameRate: 70, pixelRatio: 2),
    this.light = const SceneLevelProperties(frameRate: 30, pixelRatio: 1.25),
    this.probe = const SceneProbeProperties(),
  });

  final SceneLevelProperties full;

  final SceneLevelProperties light;

  final SceneProbeProperties probe;
}

final class SceneLevelProperties {
  const SceneLevelProperties({this.frameRate = 60, this.pixelRatio = 2});

  final double frameRate;

  final double pixelRatio;
}

final class SceneProbeProperties {
  const SceneProbeProperties({
    this.enabled = true,
    this.delay = const Duration(seconds: 4),
    this.frames = 90,
    this.frameTime = const Duration(milliseconds: 12),
  });

  final bool enabled;

  final Duration delay;

  final int frames;

  final Duration frameTime;
}
