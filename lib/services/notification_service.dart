import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Daily streak-reminder notification. Uses inexact scheduling so no
/// exact-alarm permission is needed; the reminder fires within a few
/// minutes of the chosen time, which is fine for a nudge.
class NotificationService {
  NotificationService._();

  static const _reminderId = 1;
  static final _plugin = FlutterLocalNotificationsPlugin();
  static var _ready = false;

  /// Call once before scheduling; safe to call repeatedly.
  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final localZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localZone));
    } catch (_) {
      // Fall back to UTC if the platform lookup fails.
    }
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  /// Android 13+ runtime permission. Returns true when granted.
  static Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  static Future<void> scheduleDailyReminder(int hour, int minute) async {
    await init();
    await _plugin.cancel(_reminderId);

    var next = tz.TZDateTime(
      tz.local,
      tz.TZDateTime.now(tz.local).year,
      tz.TZDateTime.now(tz.local).month,
      tz.TZDateTime.now(tz.local).day,
      hour,
      minute,
    );
    if (next.isBefore(tz.TZDateTime.now(tz.local))) {
      next = next.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _reminderId,
      'Professor Hoot misses you! 🦉',
      'Keep your streak alive — play one quick brain game!',
      next,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily reminder',
          channelDescription: 'Daily streak reminder',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      // Repeat at the same time every day.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelReminder() async {
    await init();
    await _plugin.cancel(_reminderId);
  }
}
