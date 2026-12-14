import 'package:flutter/foundation.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';

@Component()
class LocalGeneration extends ChangeNotifier implements SceneCondition {
  var _running = 0;

  @override
  String get name => 'generating';

  @override
  bool get holds => _running > 0;

  @override
  bool get settled => true;

  @override
  String get state => holds ? 'a model on the device is answering' : 'idle';

  Future<T> during<T>(Future<T> work) async {
    _change(1);
    try {
      return await work;
    } finally {
      _change(-1);
    }
  }

  Stream<T> whileListening<T>(Stream<T> stream) async* {
    _change(1);
    try {
      yield* stream;
    } finally {
      _change(-1);
    }
  }

  void _change(int by) {
    final held = holds;
    _running += by;
    if (holds != held) {
      notifyListeners();
    }
  }
}
