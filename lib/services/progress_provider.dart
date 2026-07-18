import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/haptics.dart';
import '../core/sounds.dart';
import '../models/app_settings.dart';
import '../models/badge.dart';
import '../models/daily_stats.dart';
import '../models/lesson_path.dart';
import '../models/player_progress.dart';
import '../models/quest.dart';
import '../models/session_result.dart';
import '../models/shop_item.dart';
import 'progress_repository.dart';
import 'storage_service.dart';

/// Overridden with a real instance in main() after Hive is initialized.
final storageServiceProvider = Provider<StorageService>(
  (ref) => throw UnimplementedError('Override in main()'),
);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(ref.watch(storageServiceProvider)),
);

final playerProgressProvider =
    StateNotifierProvider<PlayerProgressNotifier, PlayerProgress>(
  (ref) => PlayerProgressNotifier(ref.watch(progressRepositoryProvider)),
);

/// The kid's name; null until onboarding is done.
final playerNameProvider = StateNotifierProvider<PlayerNameNotifier, String?>(
  (ref) => PlayerNameNotifier(ref.watch(storageServiceProvider)),
);

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(ref.watch(progressRepositoryProvider)),
);

final dailyStatsProvider = StateNotifierProvider<DailyStatsNotifier, DailyStats>(
  (ref) => DailyStatsNotifier(ref.watch(progressRepositoryProvider)),
);

/// The full 5-world path with node statuses derived from progress.
final worldPathProvider = Provider<List<WorldSection>>(
  (ref) => buildWorldPath(
    ref.watch(playerProgressProvider.select((p) => p.completedLessons)),
  ),
);

/// Today's 3 quests with live progress.
final dailyQuestsProvider = Provider<List<QuestState>>((ref) {
  final stats = ref.watch(dailyStatsProvider);
  return stats.questIds.map((id) {
    final def = questById(id);
    return QuestState(
      def: def,
      progress: math.min(def.progressOf(stats), def.target),
      claimed: stats.claimedQuestIds.contains(id),
    );
  }).toList();
});

final sessionServiceProvider = Provider<SessionService>(SessionService.new);

class QuestState {
  const QuestState({
    required this.def,
    required this.progress,
    required this.claimed,
  });

  final QuestDef def;
  final int progress;
  final bool claimed;

  bool get complete => progress >= def.target;
  bool get claimable => complete && !claimed;
}

class PlayerNameNotifier extends StateNotifier<String?> {
  PlayerNameNotifier(this._storage) : super(_storage.playerName);

  final StorageService _storage;

  void setName(String name) {
    state = name;
    _storage.savePlayerName(name);
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._repo) : super(_repo.loadSettings()) {
    AppHaptics.enabled = state.hapticsOn;
    AppSounds.enabled = state.soundOn;
  }

  final ProgressRepository _repo;

  void update(AppSettings Function(AppSettings) change) {
    state = change(state);
    AppHaptics.enabled = state.hapticsOn;
    AppSounds.enabled = state.soundOn;
    _repo.saveSettings(state);
  }
}

class DailyStatsNotifier extends StateNotifier<DailyStats> {
  DailyStatsNotifier(this._repo) : super(_repo.loadToday());

  final ProgressRepository _repo;

  /// Re-loads (and re-rolls quests) if the calendar day changed while
  /// the app stayed open.
  void refreshDay() {
    if (state.dateKey != DailyStats.keyFor(DateTime.now())) {
      state = _repo.loadToday();
    }
  }

  void apply(DailyStats Function(DailyStats) change) {
    refreshDay();
    state = change(state);
    _repo.saveDay(state);
  }
}

class PlayerProgressNotifier extends StateNotifier<PlayerProgress> {
  PlayerProgressNotifier(this._repo) : super(_repo.load());

  final ProgressRepository _repo;

  void update(PlayerProgress Function(PlayerProgress) change) {
    state = change(state);
    _repo.save(state);
  }

  void loseHeart() {
    if (state.hearts > 0) {
      update((p) => p.copyWith(hearts: p.hearts - 1));
    }
  }

  bool buyItem(ShopItem item) {
    if (state.gems < item.price) return false;
    if (item.id == kStreakFreezeId) {
      if (state.streakFreezes >= kMaxStreakFreezes) return false;
      update((p) => p.copyWith(
            gems: p.gems - item.price,
            streakFreezes: p.streakFreezes + 1,
          ));
      return true;
    }
    if (state.ownedItems.contains(item.id)) return false;
    update((p) => p.copyWith(
          gems: p.gems - item.price,
          ownedItems: [...p.ownedItems, item.id],
        ));
    // New cosmetics go straight onto the mascot — instant payoff.
    if (item.isWearable) equipItem(item);
    return true;
  }

  /// Toggles a wearable on/off the mascot (one accessory + one outfit).
  void equipItem(ShopItem item) {
    if (!item.isWearable || !state.ownedItems.contains(item.id)) return;
    if (item.category == ShopCategory.accessory) {
      update((p) => p.copyWith(
            equippedAccessory:
                p.equippedAccessory == item.id ? null : item.id,
          ));
    } else {
      update((p) => p.copyWith(
            equippedOutfit: p.equippedOutfit == item.id ? null : item.id,
          ));
    }
  }

  void setAvatar(int index) => update((p) => p.copyWith(avatarIndex: index));

  /// One free chest per day. Returns the gems won, or null if already
  /// claimed today.
  int? claimDailyChest() {
    final today = DailyStats.keyFor(DateTime.now());
    if (state.lastDailyChestDate == today) return null;
    final gems = 10 + math.Random().nextInt(16);
    update((p) => p.copyWith(
          lastDailyChestDate: today,
          gems: p.gems + gems,
        ));
    return gems;
  }
}

/// Coordinates everything that happens when a game session ends:
/// player progress, daily stats, badge awards — all persisted to Hive
/// before the session-complete screen is shown.
class SessionService {
  SessionService(this._ref);

  final Ref _ref;

  /// Streak days that pay a gem bonus the first time they're reached.
  static const _streakMilestones = [3, 7, 14, 30, 60, 100];

  SessionResult finishSession({
    required String gameId,
    required String skillId,
    required int correctCount,
    required int totalCount,
    required int comboMax,
    required Duration duration,
    int worldTier = 0,
    bool isBoss = false,
  }) {
    final progressNotifier = _ref.read(playerProgressProvider.notifier);
    final statsNotifier = _ref.read(dailyStatsProvider.notifier);
    final before = _ref.read(playerProgressProvider);
    final random = math.Random();

    final perfect = totalCount > 0 && correctCount == totalCount;
    final baseXp = correctCount * 3 +
        (comboMax >= 3 ? comboMax * 2 : 0) +
        (perfect ? 5 : 0) +
        worldTier * 2;
    final xp = isBoss ? baseXp * 2 : baseXp; // bosses pay double
    final gems = 3 + (perfect ? 3 : 0);
    final now = DateTime.now();

    // Surprise chest: guaranteed on bosses, ~1 in 4 otherwise.
    final chestGems = (isBoss || random.nextInt(4) == 0)
        ? 5 + random.nextInt(16)
        : 0;

    final newStreak = _bumpedStreak(before, now);
    final streakExtended = newStreak > before.streak ||
        (before.streak == 0 && newStreak == 1);

    // First-time streak milestones pay a gem bonus.
    var streakBonusGems = 0;
    final claimedMilestones = List<int>.from(before.streakMilestonesClaimed);
    for (final m in _streakMilestones) {
      if (newStreak >= m && !claimedMilestones.contains(m)) {
        claimedMilestones.add(m);
        streakBonusGems += m * 5;
      }
    }

    // 1. Player progress.
    progressNotifier.update((p) => p.copyWith(
          xp: p.xp + xp,
          gems: p.gems + gems + chestGems + streakBonusGems,
          completedLessons: p.completedLessons + 1,
          streak: newStreak,
          longestStreak: math.max(p.longestStreak, newStreak),
          bestCombo: math.max(p.bestCombo, comboMax),
          playedBefore9am: p.playedBefore9am || now.hour < 9,
          perfectGamesTotal: p.perfectGamesTotal + (perfect ? 1 : 0),
          bossWins: p.bossWins + (isBoss ? 1 : 0),
          streakMilestonesClaimed: claimedMilestones,
          skillXp: {...p.skillXp, skillId: (p.skillXp[skillId] ?? 0) + xp},
          lastPlayedAt: now,
        ));

    // Level-up moment (checked on the skill that was just trained).
    final levelBefore = before.levelForSkill(skillId);
    final levelAfter =
        _ref.read(playerProgressProvider).levelForSkill(skillId);

    // 2. Daily stats (quests read from these). Every session counts as
    // at least one minute so goal/quest progress moves visibly.
    final beforeMinutes = _ref.read(dailyStatsProvider).minutesPlayed;
    statsNotifier.apply((s) => s.copyWith(
          xpEarned: s.xpEarned + xp,
          secondsPlayed:
              s.secondsPlayed + math.max(60, duration.inSeconds),
          sessions: s.sessions + 1,
          perfectGames: s.perfectGames + (perfect ? 1 : 0),
          bestCombo: math.max(s.bestCombo, comboMax),
          gamesPlayed: s.gamesPlayed.contains(gameId)
              ? s.gamesPlayed
              : [...s.gamesPlayed, gameId],
        ));

    // Daily goal just reached → celebration + gem bonus.
    final goalMinutes = _ref.read(settingsProvider).dailyGoalMinutes;
    final afterMinutes = _ref.read(dailyStatsProvider).minutesPlayed;
    final goalJustReached =
        beforeMinutes < goalMinutes && afterMinutes >= goalMinutes;
    if (goalJustReached) {
      progressNotifier.update((p) => p.copyWith(gems: p.gems + 15));
    }

    // 3. Badge awards.
    final after = _ref.read(playerProgressProvider);
    final newBadges = <BadgeDef>[];
    final earned = Map<String, String>.from(after.badges);
    for (final badge in kBadges) {
      if (!earned.containsKey(badge.id) && badge.isComplete(after)) {
        earned[badge.id] = now.toIso8601String();
        newBadges.add(badge);
      }
    }
    if (newBadges.isNotEmpty) {
      progressNotifier.update((p) => p.copyWith(badges: earned));
    }

    final stats = _ref.read(dailyStatsProvider);
    final settings = _ref.read(settingsProvider);

    return SessionResult(
      gameId: gameId,
      skillId: skillId,
      xpEarned: xp,
      gemsEarned: gems,
      correctCount: correctCount,
      totalCount: totalCount,
      comboMax: comboMax,
      streak: newStreak,
      streakExtended: streakExtended,
      newBadges: newBadges,
      minutesToday: stats.minutesPlayed,
      goalMinutes: settings.dailyGoalMinutes,
      isBoss: isBoss,
      chestGems: chestGems,
      streakBonusGems: streakBonusGems,
      newSkillLevel: levelAfter > levelBefore ? levelAfter : null,
      goalJustReached: goalJustReached,
    );
  }

  /// Claims a completed quest's chest: rewards XP + gems.
  void claimQuest(QuestDef quest) {
    _ref.read(dailyStatsProvider.notifier).apply((s) => s.copyWith(
          claimedQuestIds: [...s.claimedQuestIds, quest.id],
          xpEarned: s.xpEarned + quest.rewardXp,
        ));
    _ref.read(playerProgressProvider.notifier).update((p) => p.copyWith(
          xp: p.xp + quest.rewardXp,
          gems: p.gems + quest.rewardGems,
          questsClaimedTotal: p.questsClaimedTotal + 1,
        ));
  }

  /// Streak: +1 once per new day; a missed day consumes a streak freeze
  /// (shop item) instead of resetting.
  int _bumpedStreak(PlayerProgress p, DateTime now) {
    final last = p.lastPlayedAt;
    if (last == null) return p.streak + 1;

    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(last.year, last.month, last.day);
    final gap = today.difference(lastDay).inDays;

    if (gap == 0) return p.streak == 0 ? 1 : p.streak;
    if (gap == 1) return p.streak + 1;
    if (p.streakFreezes > 0) {
      _ref.read(playerProgressProvider.notifier).update(
            (prev) => prev.copyWith(streakFreezes: prev.streakFreezes - 1),
          );
      return p.streak + 1;
    }
    return 1;
  }
}
