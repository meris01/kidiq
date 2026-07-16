import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'player_progress.dart';

/// A badge definition with a progress function evaluated against the
/// player's stats. Earned timestamps live in [PlayerProgress.badges].
class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.target,
    required this.progressOf,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int target;

  /// Current progress toward [target].
  final int Function(PlayerProgress progress) progressOf;

  bool isComplete(PlayerProgress progress) => progressOf(progress) >= target;
}

int _bestStreak(PlayerProgress p) => math.max(p.streak, p.longestStreak);

BadgeDef _streak(int days, String name) => BadgeDef(
      id: 'streak-$days',
      name: name,
      description: 'Train $days days in a row.',
      icon: days >= 30
          ? Icons.emoji_events_rounded
          : days >= 14
              ? Icons.whatshot_rounded
              : Icons.local_fire_department_rounded,
      color: AppColors.amber,
      target: days,
      progressOf: _bestStreak,
    );

BadgeDef _skill(String skillId, String skillName, int level, IconData icon,
        Color color) =>
    BadgeDef(
      id: '$skillId-lv$level',
      name: '$skillName ${level >= 10 ? 'Legend' : level >= 5 ? 'Star' : 'Ace'}',
      description: 'Reach level $level in $skillName.',
      icon: icon,
      color: color,
      target: level,
      progressOf: (p) => p.levelForSkill(skillId),
    );

BadgeDef _combo(int count, String name) => BadgeDef(
      id: 'combo-$count',
      name: name,
      description: 'Get $count correct answers in a row.',
      icon: Icons.bolt_rounded,
      color: AppColors.primary,
      target: count,
      progressOf: (p) => p.bestCombo,
    );

BadgeDef _perfect(int count, String name) => BadgeDef(
      id: 'perfect-$count',
      name: name,
      description: count == 1
          ? 'Finish a game with 100% accuracy.'
          : 'Finish $count games with 100% accuracy.',
      icon: Icons.star_rounded,
      color: AppColors.amber,
      target: count,
      progressOf: (p) => p.perfectGamesTotal,
    );

BadgeDef _lessons(int count, String name, IconData icon) => BadgeDef(
      id: 'lessons-$count',
      name: name,
      description: count == 1
          ? 'Finish your very first lesson.'
          : 'Finish $count lessons.',
      icon: icon,
      color: AppColors.skyBlue,
      target: count,
      progressOf: (p) => p.completedLessons,
    );

BadgeDef _xp(int amount, String name) => BadgeDef(
      id: 'xp-$amount',
      name: name,
      description: 'Earn $amount XP in total.',
      icon: Icons.school_rounded,
      color: AppColors.green,
      target: amount,
      progressOf: (p) => p.xp,
    );

/// 36 badges in tiered families so every category stays alive.
final kBadges = <BadgeDef>[
  // Lessons: 4
  _lessons(1, 'First Steps', Icons.flag_rounded),
  _lessons(10, 'Getting Going', Icons.directions_walk_rounded),
  _lessons(50, 'Brain Builder', Icons.fitness_center_rounded),
  _lessons(100, 'Centurion', Icons.stars_rounded),

  // Streaks: 6
  _streak(3, 'On Fire'),
  _streak(7, 'Week Warrior'),
  _streak(14, 'Fortnight Force'),
  _streak(30, 'Marathon Mind'),
  _streak(60, 'Iron Will'),
  _streak(100, 'Unstoppable'),

  // Skill mastery: 12 (levels 3 / 5 / 10 per skill)
  for (final level in const [3, 5, 10]) ...[
    _skill('logic', 'Logic', level, Icons.psychology_rounded,
        AppColors.primary),
    _skill('memory', 'Memory', level, Icons.extension_rounded,
        AppColors.skyBlue),
    _skill('focus', 'Focus', level, Icons.center_focus_strong_rounded,
        AppColors.green),
    _skill('math', 'Math', level, Icons.calculate_rounded, AppColors.amber),
  ],

  // Combos: 3
  _combo(5, 'Combo Kid'),
  _combo(10, 'Combo Legend'),
  _combo(15, 'Combo Master'),

  // Perfect games: 3
  _perfect(1, 'Flawless'),
  _perfect(10, 'Perfectionist'),
  _perfect(50, 'Diamond Mind'),

  // XP: 3
  _xp(500, 'Brainiac'),
  _xp(2000, 'Mastermind'),
  _xp(10000, 'Galaxy Brain'),

  // Quests: 2
  BadgeDef(
    id: 'quests-10',
    name: 'Quest Hunter',
    description: 'Claim 10 daily quest chests.',
    icon: Icons.card_giftcard_rounded,
    color: AppColors.red,
    target: 10,
    progressOf: (p) => p.questsClaimedTotal,
  ),
  BadgeDef(
    id: 'quests-50',
    name: 'Quest Champion',
    description: 'Claim 50 daily quest chests.',
    icon: Icons.redeem_rounded,
    color: AppColors.red,
    target: 50,
    progressOf: (p) => p.questsClaimedTotal,
  ),

  // Bosses: 2
  BadgeDef(
    id: 'boss-1',
    name: 'Boss Slayer',
    description: 'Beat your first boss challenge.',
    icon: Icons.military_tech_rounded,
    color: AppColors.amber,
    target: 1,
    progressOf: (p) => p.bossWins,
  ),
  BadgeDef(
    id: 'boss-10',
    name: 'Boss Crusher',
    description: 'Beat 10 boss challenges.',
    icon: Icons.emoji_events_rounded,
    color: AppColors.amber,
    target: 10,
    progressOf: (p) => p.bossWins,
  ),

  // Special: 1
  BadgeDef(
    id: 'early-bird',
    name: 'Early Bird',
    description: 'Play a game before 9 in the morning.',
    icon: Icons.wb_sunny_rounded,
    color: AppColors.amber,
    target: 1,
    progressOf: (p) => p.playedBefore9am ? 1 : 0,
  ),
];

BadgeDef badgeById(String id) => kBadges.firstWhere((b) => b.id == id);
