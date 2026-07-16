import 'package:flutter/material.dart';

import '../../models/lesson_path.dart';
import 'boss/boss_game.dart';
import 'focus/number_hunt_game.dart';
import 'focus/odd_one_out_game.dart';
import 'focus/stroop_tap_game.dart';
import 'logic/pattern_game.dart';
import 'logic/rule_finder_game.dart';
import 'logic/shape_sudoku_game.dart';
import 'math/balance_scale_game.dart';
import 'math/math_sprint_game.dart';
import 'math/quick_compare_game.dart';
import 'memory/memory_matrix_game.dart';
import 'memory/simon_sequence_game.dart';
import 'memory/what_changed_game.dart';

/// Routes a launch config to its game. Every skill has 3 distinct
/// games that rotate along the lesson path, plus the unit boss.
class GameLauncher extends StatelessWidget {
  const GameLauncher({super.key, required this.config});

  final GameLaunchConfig config;

  @override
  Widget build(BuildContext context) {
    final tier = config.worldTier;
    if (config.isBoss) {
      return BossGame(skillId: config.skillId, tier: tier);
    }

    return switch ((config.skillId, config.variant % kGamesPerSkill)) {
      ('logic', 0) => PatternGame(tier: tier),
      ('logic', 1) => ShapeSudokuGame(tier: tier),
      ('logic', 2) => RuleFinderGame(tier: tier),
      ('memory', 0) => MemoryMatrixGame(tier: tier),
      ('memory', 1) => SimonSequenceGame(tier: tier),
      ('memory', 2) => WhatChangedGame(tier: tier),
      ('focus', 0) => OddOneOutGame(tier: tier),
      ('focus', 1) => NumberHuntGame(tier: tier),
      ('focus', 2) => StroopTapGame(tier: tier),
      ('math', 0) => MathSprintGame(tier: tier),
      ('math', 1) => BalanceScaleGame(tier: tier),
      ('math', 2) => QuickCompareGame(tier: tier),
      _ => PatternGame(tier: tier),
    };
  }
}
