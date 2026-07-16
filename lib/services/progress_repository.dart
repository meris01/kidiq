import 'dart:math';

import '../models/app_settings.dart';
import '../models/daily_stats.dart';
import '../models/player_progress.dart';
import '../models/quest.dart';
import 'storage_service.dart';

/// Single source of truth for persisted state, backed by Hive.
class ProgressRepository {
  ProgressRepository(this._storage);

  final StorageService _storage;

  // ---- Player progress ----

  /// Seeds mock data on first launch: unit 1 fully complete and
  /// unit 2 lesson 2 as the current lesson (5 + 1 = 6 lessons done).
  PlayerProgress load() {
    final saved = _storage.loadProgressMap();
    if (saved != null) {
      var progress = PlayerProgress.fromMap(saved);
      // Refill hearts at the start of a new day.
      final last = progress.lastPlayedAt;
      final now = DateTime.now();
      if (last == null ||
          DateTime(last.year, last.month, last.day) !=
              DateTime(now.year, now.month, now.day)) {
        progress = progress.copyWith(hearts: PlayerProgress.maxHearts);
        save(progress);
      }
      return progress;
    }

    final seed = PlayerProgress(
      xp: 150,
      gems: 150,
      streak: 5,
      longestStreak: 5,
      hearts: PlayerProgress.maxHearts,
      completedLessons: 6,
      skillXp: const {'logic': 150},
      lastPlayedAt: DateTime.now().subtract(const Duration(days: 1)),
      joinedAt: DateTime.now(),
    );
    save(seed);
    return seed;
  }

  Future<void> save(PlayerProgress progress) =>
      _storage.saveProgressMap(progress.toMap());

  // ---- Settings ----

  AppSettings loadSettings() {
    final saved = _storage.loadSettingsMap();
    return saved == null ? const AppSettings() : AppSettings.fromMap(saved);
  }

  Future<void> saveSettings(AppSettings settings) =>
      _storage.saveSettingsMap(settings.toMap());

  // ---- Daily stats & quests ----

  /// Loads today's stats, creating them (with 3 daily quests picked
  /// deterministically from the pool) if this is the first activity today.
  DailyStats loadToday() {
    final key = DailyStats.keyFor(DateTime.now());
    final all = _storage.loadDailyStatsMap();
    final raw = all[key];
    if (raw is Map) return DailyStats.fromMap(raw);

    final today = DailyStats(dateKey: key, questIds: _pickDailyQuests());
    saveDay(today);
    return today;
  }

  /// Same 3 quests all day, different mix each day.
  List<String> _pickDailyQuests() {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final ids = kQuestPool.map((q) => q.id).toList()
      ..shuffle(Random(seed));
    return ids.take(3).toList();
  }

  Future<void> saveDay(DailyStats stats) async {
    final all = Map<dynamic, dynamic>.from(_storage.loadDailyStatsMap());
    all[stats.dateKey] = stats.toMap();
    // Keep only the most recent 30 days.
    if (all.length > 30) {
      final keys = all.keys.cast<String>().toList()..sort();
      for (final key in keys.take(all.length - 30)) {
        all.remove(key);
      }
    }
    await _storage.saveDailyStatsMap(all);
  }

  /// Stats for the last [days] days (today last), zero-filled for
  /// days with no activity. Used by the weekly chart and dashboard.
  List<DailyStats> recentDays(int days) {
    final all = _storage.loadDailyStatsMap();
    final now = DateTime.now();
    return List.generate(days, (i) {
      final date = now.subtract(Duration(days: days - 1 - i));
      final key = DailyStats.keyFor(date);
      final raw = all[key];
      return raw is Map
          ? DailyStats.fromMap(raw)
          : DailyStats(dateKey: key);
    });
  }
}
