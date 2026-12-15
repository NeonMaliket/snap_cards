import 'dart:ui' show AppLifecycleState, Color;

import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:snap_cards/spring_gen/log.spring.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Log()
@Component()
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

  static const _away = {
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.detached,
  };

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
    await _allowed();
  }

  Future<void> show(int id, String title, String body) async {
    final state = WidgetsBinding.instance.lifecycleState;
    if (!_away.contains(state)) {
      log.info('The app is on screen ($state), no notification: $title');
      return;
    }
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
