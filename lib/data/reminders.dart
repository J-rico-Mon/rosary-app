import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// One notification to schedule.
class ScheduledReminder {
  const ScheduledReminder({required this.at, required this.title, required this.body});

  /// Local time.
  final DateTime at;
  final String title;
  final String body;
}

/// Puts the daily reminders on the phone. Everything stays on the device.
class Reminders {
  Reminders._();

  static final instance = Reminders._();

  /// Reminders use ids 100 to 130, so they never touch other notifications.
  static const _firstId = 100;
  static const maxScheduled = 31;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Ask for permission only when the person turns reminders on.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _ready = true;
  }

  /// Shows the system prompt where the phone needs one. True if allowed.
  Future<bool> requestPermission() async {
    await _init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(alert: true, sound: true) ?? false;
    }
    return true;
  }

  /// Replaces every scheduled reminder with [items] (at most [maxScheduled]).
  Future<void> replaceAll(List<ScheduledReminder> items, {required String channelName}) async {
    await _init();
    for (var i = 0; i < maxScheduled; i++) {
      await _plugin.cancel(id: _firstId + i);
    }
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminder',
        channelName,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );
    for (var i = 0; i < items.length && i < maxScheduled; i++) {
      final item = items[i];
      await _plugin.zonedSchedule(
        id: _firstId + i,
        // The exact moment, given in UTC; it was worked out in local time.
        scheduledDate: tz.TZDateTime.from(item.at, tz.UTC),
        notificationDetails: details,
        // A gentle reminder can be a few minutes late; this needs no
        // extra alarm permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: item.title,
        body: item.body,
      );
    }
  }
}
