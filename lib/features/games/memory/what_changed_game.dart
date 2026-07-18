import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

const _emojiPool = <String>[
  '🍎', '🍌', '🍇', '🍓', '🍊', '🥝', '🍉', '🍒',
  '🐶', '🐱', '🦊', '🐼', '🐸', '🦁', '🐷', '🐵',
  '⚽', '🏀', '🎈', '🎁', '🚗', '✈️', '🚀', '⛵',
];

/// Scene memory: study the pictures, then spot which one was
/// secretly swapped while you blinked.
class WhatChangedGame extends ConsumerStatefulWidget {
  const WhatChangedGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<WhatChangedGame> createState() => _WhatChangedGameState();
}

class _WhatChangedGameState extends ConsumerState<WhatChangedGame>
    with GameRunner<WhatChangedGame> {
  final _random = Random();

  late List<String> _before;
  late List<String> _after;
  late int _changedIndex;
  late int _columns;
  var _memorizing = true;
  int? _tapped;
  int _roundToken = 0;

  @override
  String get gameId => 'what-changed';

  @override
  String get skillId => 'memory';

  @override
  int get totalRounds => 8;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    final count = (4 + d ~/ 2).clamp(4, 9);
    _columns = count <= 6 ? 3 : 3;

    final pool = List<String>.from(_emojiPool)..shuffle(_random);
    _before = pool.take(count).toList();

    _changedIndex = _random.nextInt(count);
    final replacement = pool[count]; // guaranteed unused
    _after = List<String>.from(_before);
    _after[_changedIndex] = replacement;

    _memorizing = true;
    _tapped = null;

    final token = ++_roundToken;
    final studyMs = (2600 - d * 100).clamp(1400, 2600);
    Future<void>.delayed(Duration(milliseconds: studyMs), () {
      if (mounted && token == _roundToken) {
        setState(() => _memorizing = false);
      }
    });
  }

  void _onTap(int index) {
    if (_memorizing || roundLocked) return;
    setState(() => _tapped = index);
    answer(index == _changedIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _memorizing ? _before : _after;

    return GameShell(
      unit: unitBySkillId(skillId),
      round: round,
      totalRounds: totalRounds,
      combo: combo,
      feedback: feedback,
      child: Column(
        children: [
          Text(
            _memorizing ? 'Remember these! 👀' : 'What changed?',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _memorizing
                ? 'Study them carefully…'
                : 'One picture was swapped — tap it!',
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          GridView.count(
            crossAxisCount: _columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (var i = 0; i < items.length; i++)
                GestureDetector(
                  onTap: () => _onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _borderFor(i),
                        width: _borderFor(i) == AppColors.border ? 1 : 3,
                      ),
                    ),
                    alignment: Alignment.center,
                    child:
                        Text(items[i], style: const TextStyle(fontSize: 38)),
                  ),
                ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Color _borderFor(int index) {
    if (!roundLocked) return AppColors.border;
    if (index == _changedIndex) return AppColors.green;
    if (index == _tapped) return AppColors.red;
    return AppColors.border;
  }
}
