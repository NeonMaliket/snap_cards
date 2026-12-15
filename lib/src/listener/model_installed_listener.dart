import 'package:snap_cards/src/features/ai/model_installed.dart';
import 'package:snap_cards/src/shared/notifications.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Component()
@ConditionalOnProperty('snap-cards.notifications.enabled')
class ModelInstalledListener {
  ModelInstalledListener(this._notifications);

  static const _id = 2;

  final Notifications _notifications;

  @EventListener()
  Future<void> installed(ModelInstalled event) => _notifications.show(
    _id,
    '${event.name} is installed',
    'It now generates quizzes on this device',
  );
}
