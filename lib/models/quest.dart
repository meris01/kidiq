import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'daily_stats.dart';

/// A daily quest template. Progress is computed from today's [DailyStats].
class QuestDef {
  const QuestDef({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.target,
    required this.rewardXp,
    required this.rewardGems,
    required this.progressOf,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final int target;
  final int rewardXp;
  final int rewardGems;
  final int Function(DailyStats stats) progressOf;
}

/// Pool the 3 daily quests are drawn from.
final kQuestPool = <QuestDef>[
  QuestDef(
    id: 'xp-30',
    title: 'Earn 30 XP',
    icon: Icons.bolt_rounded,
    color: AppColors.amber,
    target: 30,
    rewardXp: 10,
    rewardGems: 5,
    progressOf: (s) => s.xpEarned,
  ),
  QuestDef(
    id: 'games-2',
    title: 'Play 2 different games',
    icon: Icons.videogame_asset_rounded,
    color: AppColors.skyBlue,
    target: 2,
    rewardXp: 10,
    rewardGems: 5,
    progressOf: (s) => s.gamesPlayed.length,
  ),
  QuestDef(
    id: 'combo-5',
    title: 'Get a 5-combo',
    icon: Icons.local_fire_department_rounded,
    color: AppColors.red,
    target: 5,
    rewardXp: 15,
    rewardGems: 5,
    progressOf: (s) => s.bestCombo,
  ),
  QuestDef(
    id: 'minutes-10',
    title: 'Train for 10 minutes',
    icon: Icons.timer_rounded,
    color: AppColors.green,
    target: 10,
    rewardXp: 10,
    rewardGems: 5,
    progressOf: (s) => s.minutesPlayed,
  ),
  QuestDef(
    id: 'perfect-1',
    title: 'Get 100% in a game',
    icon: Icons.star_rounded,
    color: AppColors.amber,
    target: 1,
    rewardXp: 20,
    rewardGems: 8,
    progressOf: (s) => s.perfectGames,
  ),
  QuestDef(
    id: 'sessions-3',
    title: 'Finish 3 lessons',
    icon: Icons.check_circle_rounded,
    color: AppColors.primary,
    target: 3,
    rewardXp: 15,
    rewardGems: 6,
    progressOf: (s) => s.sessions,
  ),
];

QuestDef questById(String id) => kQuestPool.firstWhere((q) => q.id == id);
