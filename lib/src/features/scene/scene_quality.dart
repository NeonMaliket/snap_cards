import 'dart:async';
import 'dart:math' show min;

import 'package:flutter/scheduler.dart';
import 'package:snap_cards/spring_gen/log.spring.dart';
import 'package:snap_cards/src/config/scene_quality_properties.dart';
import 'package:snap_cards/src/features/ai/local_generation.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Log()
@ChangeNotifierComponent(exclude: ['start', 'stop'])
class SceneQuality {
  SceneQuality(this._generation, this._properties);

  final LocalGeneration _generation;
  final SceneQualityProperties _properties;
  final _frames = <Duration>[];
  Timer? _wait;
  var _measuring = false;
  var _weak = false;

  bool get light => _weak || _generation.running;

  SceneLevelProperties get level =>
      light ? _properties.light : _properties.full;

  @PostConstruct()
  void start() {
    final probe = _properties.probe;
    if (probe.enabled) {
      _wait = Timer(probe.delay, () {
        _measuring = true;
        SchedulerBinding.instance.addTimingsCallback(_measure);
      });
    }
  }

  @PreDestroy()
  void stop() {
    _wait?.cancel();
    _quit();
  }

  void judge(Duration middle, Duration worst) {
    _weak = middle > _properties.probe.frameTime;
    log.info(
      'Scene frames: middle ${middle.inMicroseconds / 1000} ms, '
      '90% ${worst.inMicroseconds / 1000} ms; '
      '${_weak ? 'the light scene from now on' : 'the full scene'}',
    );
  }

  void _measure(List<FrameTiming> timings) {
    if (_generation.running) {
      return;
    }
    for (final timing in timings) {
      _frames.add(
        timing.buildDuration > timing.rasterDuration
            ? timing.buildDuration
            : timing.rasterDuration,
      );
    }
    if (_frames.length < _properties.probe.frames) {
      return;
    }
    _quit();
    _frames.sort();
    judge(
      _frames[_frames.length ~/ 2],
      _frames[min(_frames.length - 1, _frames.length * 9 ~/ 10)],
    );
  }

  void _quit() {
    if (_measuring) {
      _measuring = false;
      SchedulerBinding.instance.removeTimingsCallback(_measure);
    }
  }
}
