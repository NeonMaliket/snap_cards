import 'package:snap_cards/src/features/quiz/service/quiz_generated.dart';
import 'package:snap_cards/src/shared/notifications.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Component()
@ConditionalOnProperty('snap-cards.notifications.enabled')
class QuizGeneratedListener {
  QuizGeneratedListener(this._notifications);

  static const _id = 1;

  final Notifications _notifications;

  @EventListener()
  Future<void> generated(QuizGenerated event) => _notifications.show(
    _id,
    'Quiz is ready',
    switch (event.stats) {
      final stats? => '${stats.model} · ${stats.seconds} s',
      null => 'Tap to take it',
    },
  );
}
