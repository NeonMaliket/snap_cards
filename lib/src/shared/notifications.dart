import 'dart:ui' show Color;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:snap_cards/spring_gen/log.spring.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Component()
@Log()
@ConditionalOnProperty('snap-cards.notifications.enabled')
class Notifications {
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'quiz-ready',
      'Quiz ready',
      channelDescription: 'A quiz has been generated',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFFFF3DCB),
      largeIcon: DrawableResourceAndroidBitmap('ic_notification_large'),
    ),
    iOS: DarwinNotificationDetails(),
  );

  final _plugin = FlutterLocalNotificationsPlugin();

  @PostConstruct()
  Future<void> start() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  Future<void> show(int id, String title, String body) async {
    if (!await _allowed()) {
      log.info('Notifications are not allowed');
      return;
    }
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
    );
  }

  Future<bool> _allowed() async {
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }
}
