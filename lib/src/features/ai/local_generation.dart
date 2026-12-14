import 'package:snap_cards/spring_gen/log.spring.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Log()
@ChangeNotifierComponent()
class LocalGeneration {
  var _running = 0;

  bool get running => _running > 0;

  void begin() {
    _running++;
    if (_running == 1) {
      log.info('A model on the device is answering');
    }
  }

  void end() {
    _running--;
    if (_running == 0) {
      log.info('The model on the device is done');
    }
  }
}
