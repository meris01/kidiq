/// User-adjustable settings (behind the parent gate).
/// No account/login in the MVP — everything is device-local in Hive.
class AppSettings {
  const AppSettings({
    this.dailyGoalMinutes = 10,
    this.soundOn = true,
    this.hapticsOn = true,
    this.reminderOn = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
  });

  final int dailyGoalMinutes;
  final bool soundOn;
  final bool hapticsOn;
  final bool reminderOn;
  final int reminderHour;
  final int reminderMinute;

  AppSettings copyWith({
    int? dailyGoalMinutes,
    bool? soundOn,
    bool? hapticsOn,
    bool? reminderOn,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      soundOn: soundOn ?? this.soundOn,
      hapticsOn: hapticsOn ?? this.hapticsOn,
      reminderOn: reminderOn ?? this.reminderOn,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toMap() => {
        'dailyGoalMinutes': dailyGoalMinutes,
        'soundOn': soundOn,
        'hapticsOn': hapticsOn,
        'reminderOn': reminderOn,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  factory AppSettings.fromMap(Map<dynamic, dynamic> map) => AppSettings(
        dailyGoalMinutes: map['dailyGoalMinutes'] as int? ?? 10,
        soundOn: map['soundOn'] as bool? ?? true,
        hapticsOn: map['hapticsOn'] as bool? ?? true,
        reminderOn: map['reminderOn'] as bool? ?? false,
        reminderHour: map['reminderHour'] as int? ?? 19,
        reminderMinute: map['reminderMinute'] as int? ?? 0,
      );
}
