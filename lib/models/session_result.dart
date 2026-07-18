import 'badge.dart';

/// Outcome of one game session, produced by SessionService and consumed
/// by the session-complete screen.
class SessionResult {
  const SessionResult({
    required this.gameId,
    required this.skillId,
    required this.xpEarned,
    required this.gemsEarned,
    required this.correctCount,
    required this.totalCount,
    required this.comboMax,
    required this.streak,
    required this.streakExtended,
    required this.newBadges,
    required this.minutesToday,
    required this.goalMinutes,
    this.isBoss = false,
    this.chestGems = 0,
    this.streakBonusGems = 0,
    this.newSkillLevel,
    this.goalJustReached = false,
  });

  final String gameId;
  final String skillId;
  final int xpEarned;
  final int gemsEarned;
  final int correctCount;
  final int totalCount;
  final int comboMax;
  final int streak;

  /// True when this session bumped the streak to a new day.
  final bool streakExtended;
  final List<BadgeDef> newBadges;
  final int minutesToday;
  final int goalMinutes;

  /// Boss sessions award double XP.
  final bool isBoss;

  /// Bonus gems from a surprise chest (0 = no chest dropped).
  final int chestGems;

  /// Bonus gems from hitting a streak milestone this session.
  final int streakBonusGems;

  /// Set when this session pushed the skill to a new level.
  final int? newSkillLevel;

  /// True when this session crossed the daily-goal line (+15 gem bonus).
  final bool goalJustReached;

  double get accuracy => totalCount == 0 ? 0 : correctCount / totalCount;
}
