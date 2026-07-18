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
  static const _confirmId = 2;
  static final _plugin = FlutterLocalNotificationsPlugin();
  static var _ready = false;

  /// Platform names that don't exist in the tz database under that
  /// spelling (Android often reports the legacy alias).
  static const _tzAliases = {
    'Asia/Calcutta': 'Asia/Kolkata',
    'Asia/Saigon': 'Asia/Ho_Chi_Minh',
    'Asia/Katmandu': 'Asia/Kathmandu',
    'Asia/Rangoon': 'Asia/Yangon',
    'America/Buenos_Aires': 'America/Argentina/Buenos_Aires',
  };

  /// Call once before scheduling; safe to call repeatedly.
  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _configureLocalTimezone();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  static Future<void> _configureLocalTimezone() async {
    String? name;
    try {
      name = await FlutterTimezone.getLocalTimezone();
    } catch (_) {}

    if (name != null) {
      for (final candidate in [_tzAliases[name], name]) {
        if (candidate == null) continue;
        try {
          tz.setLocalLocation(tz.getLocation(candidate));
          return;
        } catch (_) {}
      }
    }

    // Last resort: any tz location with the device's current UTC offset,
    // so the reminder still fires at the right local time.
    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(location);
        return;
      }
    }
  }

  /// Android 13+ runtime permission. Returns true when granted.
  static Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  static const _channel = AndroidNotificationDetails(
    'daily_reminder',
    'Daily reminder',
    channelDescription: 'Daily streak reminder',
    importance: Importance.high,
    priority: Priority.high,
  );

  static Future<void> scheduleDailyReminder(int hour, int minute) async {
    await init();
    await _plugin.cancel(_reminderId);

    final now = tz.TZDateTime.now(tz.local);
    var next =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (next.isBefore(now)) {
      next = next.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _reminderId,
      'Professor Hoot misses you! 🦉',
      'Keep your streak alive — play one quick brain game!',
      next,
      const NotificationDetails(android: _channel),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      // Repeat at the same time every day.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Fired the moment the reminder is turned on — instant proof to the
  /// user that notifications actually work on their device.
  static Future<void> showConfirmation(int hour, int minute) async {
    await init();
    final time = '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
    await _plugin.show(
      _confirmId,
      'Reminder is ON! 🎉',
      "I'll hoot at you every day at $time. See you then!",
      const NotificationDetails(android: _channel),
    );
  }

  static Future<void> cancelReminder() async {
    await init();
    await _plugin.cancel(_reminderId);
  }
}
