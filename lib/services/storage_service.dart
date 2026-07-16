import 'package:hive_flutter/hive_flutter.dart';

/// Thin wrapper around Hive for local persistence (no backend yet).
class StorageService {
  static const _boxName = 'kidiq_progress';
  static const _progressKey = 'player_progress';
  static const _nameKey = 'player_name';
  static const _settingsKey = 'app_settings';
  static const _dailyStatsKey = 'daily_stats';

  late Box<dynamic> _box;

  /// Must be called once before [runApp].
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<dynamic>(_boxName);
  }

  String? get playerName => _box.get(_nameKey) as String?;

  Future<void> savePlayerName(String name) => _box.put(_nameKey, name);

  /// Raw progress map, or null on first launch.
  Map<dynamic, dynamic>? loadProgressMap() {
    final raw = _box.get(_progressKey);
    return raw is Map ? raw : null;
  }

  Future<void> saveProgressMap(Map<String, dynamic> map) =>
      _box.put(_progressKey, map);

  Map<dynamic, dynamic>? loadSettingsMap() {
    final raw = _box.get(_settingsKey);
    return raw is Map ? raw : null;
  }

  Future<void> saveSettingsMap(Map<String, dynamic> map) =>
      _box.put(_settingsKey, map);

  /// Daily stats history: dateKey -> stats map.
  Map<dynamic, dynamic> loadDailyStatsMap() {
    final raw = _box.get(_dailyStatsKey);
    return raw is Map ? raw : {};
  }

  Future<void> saveDailyStatsMap(Map<dynamic, dynamic> map) =>
      _box.put(_dailyStatsKey, map);

  /// Wipes everything (used by "Reset progress" in settings).
  Future<void> clearAll() => _box.clear();
}
