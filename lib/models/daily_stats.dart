/// One calendar day of activity, keyed by 'yyyy-MM-dd'.
/// Drives daily quests, the daily goal, and the weekly chart.
class DailyStats {
  const DailyStats({
    required this.dateKey,
    this.xpEarned = 0,
    this.secondsPlayed = 0,
    this.sessions = 0,
    this.perfectGames = 0,
    this.bestCombo = 0,
    this.gamesPlayed = const [],
    this.questIds = const [],
    this.claimedQuestIds = const [],
  });

  final String dateKey;
  final int xpEarned;
  final int secondsPlayed;
  final int sessions;
  final int perfectGames;
  final int bestCombo;

  /// Distinct game ids played today.
  final List<String> gamesPlayed;

  /// The 3 quest ids picked for this day.
  final List<String> questIds;
  final List<String> claimedQuestIds;

  int get minutesPlayed => secondsPlayed ~/ 60;

  static String keyFor(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  DailyStats copyWith({
    int? xpEarned,
    int? secondsPlayed,
    int? sessions,
    int? perfectGames,
    int? bestCombo,
    List<String>? gamesPlayed,
    List<String>? questIds,
    List<String>? claimedQuestIds,
  }) {
    return DailyStats(
      dateKey: dateKey,
      xpEarned: xpEarned ?? this.xpEarned,
      secondsPlayed: secondsPlayed ?? this.secondsPlayed,
      sessions: sessions ?? this.sessions,
      perfectGames: perfectGames ?? this.perfectGames,
      bestCombo: bestCombo ?? this.bestCombo,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      questIds: questIds ?? this.questIds,
      claimedQuestIds: claimedQuestIds ?? this.claimedQuestIds,
    );
  }

  Map<String, dynamic> toMap() => {
        'dateKey': dateKey,
        'xpEarned': xpEarned,
        'secondsPlayed': secondsPlayed,
        'sessions': sessions,
        'perfectGames': perfectGames,
        'bestCombo': bestCombo,
        'gamesPlayed': gamesPlayed,
        'questIds': questIds,
        'claimedQuestIds': claimedQuestIds,
      };

  factory DailyStats.fromMap(Map<dynamic, dynamic> map) => DailyStats(
        dateKey: map['dateKey'] as String,
        xpEarned: map['xpEarned'] as int? ?? 0,
        secondsPlayed: map['secondsPlayed'] as int? ?? 0,
        sessions: map['sessions'] as int? ?? 0,
        perfectGames: map['perfectGames'] as int? ?? 0,
        bestCombo: map['bestCombo'] as int? ?? 0,
        gamesPlayed:
            (map['gamesPlayed'] as List?)?.cast<String>() ?? const [],
        questIds: (map['questIds'] as List?)?.cast<String>() ?? const [],
        claimedQuestIds:
            (map['claimedQuestIds'] as List?)?.cast<String>() ?? const [],
      );
}
