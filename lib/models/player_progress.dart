/// Persistent player state. Stored in Hive as a plain map (no codegen).
class PlayerProgress {
  const PlayerProgress({
    this.xp = 0,
    this.gems = 0,
    this.streak = 0,
    this.longestStreak = 0,
    this.hearts = maxHearts,
    this.completedLessons = 0,
    this.bestCombo = 0,
    this.avatarIndex = 0,
    this.streakFreezes = 0,
    this.playedBefore9am = false,
    this.perfectGamesTotal = 0,
    this.questsClaimedTotal = 0,
    this.bossWins = 0,
    this.skillXp = const {},
    this.ownedItems = const [],
    this.badges = const {},
    this.streakMilestonesClaimed = const [],
    this.lastDailyChestDate,
    this.equippedAccessory,
    this.equippedOutfit,
    this.lastPlayedAt,
    this.joinedAt,
  });

  static const int maxHearts = 5;

  /// XP needed to go up one skill level.
  static const int xpPerSkillLevel = 100;

  final int xp;
  final int gems;
  final int streak;
  final int longestStreak;
  final int hearts;

  /// Global count of completed lessons across all units, in path order.
  final int completedLessons;
  final int bestCombo;
  final int avatarIndex;

  /// Streak-freeze items held (bought in shop, max 2).
  final int streakFreezes;

  /// True once any session was played before 9am (Early Bird badge).
  final bool playedBefore9am;

  final int perfectGamesTotal;
  final int questsClaimedTotal;
  final int bossWins;

  /// Streak milestone days (3/7/14/…) whose gem bonus was already paid.
  final List<int> streakMilestonesClaimed;

  /// 'yyyy-MM-dd' of the last claimed daily chest.
  final String? lastDailyChestDate;

  /// Shop item ids currently worn by the mascot (cosmetics).
  final String? equippedAccessory;
  final String? equippedOutfit;

  /// Per-skill XP, keyed by skill id (logic / memory / focus / math).
  final Map<String, int> skillXp;

  /// Shop item ids the player owns.
  final List<String> ownedItems;

  /// Earned badges: badge id -> ISO-8601 earnedAt.
  final Map<String, String> badges;

  final DateTime? lastPlayedAt;
  final DateTime? joinedAt;

  int xpForSkill(String skillId) => skillXp[skillId] ?? 0;

  int levelForSkill(String skillId) =>
      xpForSkill(skillId) ~/ xpPerSkillLevel + 1;

  int xpInCurrentLevel(String skillId) =>
      xpForSkill(skillId) % xpPerSkillLevel;

  PlayerProgress copyWith({
    int? xp,
    int? gems,
    int? streak,
    int? longestStreak,
    int? hearts,
    int? completedLessons,
    int? bestCombo,
    int? avatarIndex,
    int? streakFreezes,
    bool? playedBefore9am,
    int? perfectGamesTotal,
    int? questsClaimedTotal,
    int? bossWins,
    Map<String, int>? skillXp,
    List<String>? ownedItems,
    Map<String, String>? badges,
    List<int>? streakMilestonesClaimed,
    String? lastDailyChestDate,
    Object? equippedAccessory = _sentinel,
    Object? equippedOutfit = _sentinel,
    DateTime? lastPlayedAt,
    DateTime? joinedAt,
  }) {
    return PlayerProgress(
      xp: xp ?? this.xp,
      gems: gems ?? this.gems,
      streak: streak ?? this.streak,
      longestStreak: longestStreak ?? this.longestStreak,
      hearts: hearts ?? this.hearts,
      completedLessons: completedLessons ?? this.completedLessons,
      bestCombo: bestCombo ?? this.bestCombo,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      streakFreezes: streakFreezes ?? this.streakFreezes,
      playedBefore9am: playedBefore9am ?? this.playedBefore9am,
      perfectGamesTotal: perfectGamesTotal ?? this.perfectGamesTotal,
      questsClaimedTotal: questsClaimedTotal ?? this.questsClaimedTotal,
      bossWins: bossWins ?? this.bossWins,
      skillXp: skillXp ?? this.skillXp,
      ownedItems: ownedItems ?? this.ownedItems,
      badges: badges ?? this.badges,
      streakMilestonesClaimed:
          streakMilestonesClaimed ?? this.streakMilestonesClaimed,
      lastDailyChestDate: lastDailyChestDate ?? this.lastDailyChestDate,
      equippedAccessory: equippedAccessory == _sentinel
          ? this.equippedAccessory
          : equippedAccessory as String?,
      equippedOutfit: equippedOutfit == _sentinel
          ? this.equippedOutfit
          : equippedOutfit as String?,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  /// Lets copyWith distinguish "not provided" from "set to null" (unequip).
  static const _sentinel = Object();

  Map<String, dynamic> toMap() => {
        'xp': xp,
        'gems': gems,
        'streak': streak,
        'longestStreak': longestStreak,
        'hearts': hearts,
        'completedLessons': completedLessons,
        'bestCombo': bestCombo,
        'avatarIndex': avatarIndex,
        'streakFreezes': streakFreezes,
        'playedBefore9am': playedBefore9am,
        'perfectGamesTotal': perfectGamesTotal,
        'questsClaimedTotal': questsClaimedTotal,
        'bossWins': bossWins,
        'skillXp': skillXp,
        'ownedItems': ownedItems,
        'badges': badges,
        'streakMilestonesClaimed': streakMilestonesClaimed,
        'lastDailyChestDate': lastDailyChestDate,
        'equippedAccessory': equippedAccessory,
        'equippedOutfit': equippedOutfit,
        'lastPlayedAt': lastPlayedAt?.toIso8601String(),
        'joinedAt': joinedAt?.toIso8601String(),
      };

  factory PlayerProgress.fromMap(Map<dynamic, dynamic> map) {
    DateTime? date(String key) {
      final raw = map[key] as String?;
      return raw == null ? null : DateTime.tryParse(raw);
    }

    return PlayerProgress(
      xp: map['xp'] as int? ?? 0,
      gems: map['gems'] as int? ?? 0,
      streak: map['streak'] as int? ?? 0,
      longestStreak: map['longestStreak'] as int? ?? 0,
      hearts: map['hearts'] as int? ?? maxHearts,
      completedLessons: map['completedLessons'] as int? ?? 0,
      bestCombo: map['bestCombo'] as int? ?? 0,
      avatarIndex: map['avatarIndex'] as int? ?? 0,
      streakFreezes: map['streakFreezes'] as int? ?? 0,
      playedBefore9am: map['playedBefore9am'] as bool? ?? false,
      perfectGamesTotal: map['perfectGamesTotal'] as int? ?? 0,
      questsClaimedTotal: map['questsClaimedTotal'] as int? ?? 0,
      bossWins: map['bossWins'] as int? ?? 0,
      skillXp: (map['skillXp'] as Map?)?.cast<String, int>() ?? const {},
      ownedItems: (map['ownedItems'] as List?)?.cast<String>() ?? const [],
      badges: (map['badges'] as Map?)?.cast<String, String>() ?? const {},
      streakMilestonesClaimed:
          (map['streakMilestonesClaimed'] as List?)?.cast<int>() ?? const [],
      lastDailyChestDate: map['lastDailyChestDate'] as String?,
      equippedAccessory: map['equippedAccessory'] as String?,
      equippedOutfit: map['equippedOutfit'] as String?,
      lastPlayedAt: date('lastPlayedAt'),
      joinedAt: date('joinedAt'),
    );
  }
}
