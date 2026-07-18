import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// Focus training: one tile is a slightly different shade — find it.
/// Grids get bigger and shades get closer as rounds progress.
class OddOneOutGame extends ConsumerStatefulWidget {
  const OddOneOutGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<OddOneOutGame> createState() => _OddOneOutGameState();
}

class _OddOneOutGameState extends ConsumerState<OddOneOutGame>
    with GameRunner<OddOneOutGame> {
  final _random = Random();

  static const _palette = <Color>[
    AppColors.primary,
    AppColors.skyBlue,
    AppColors.green,
    AppColors.amber,
    AppColors.red,
  ];

  late int _gridSize;
  late int _oddIndex;
  late Color _baseColor;
  late Color _oddColor;

  @override
  String get gameId => 'odd-one-out';

  @override
  String get skillId => 'focus';

  @override
  int get totalRounds => 10;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    _gridSize = d < 3 ? 3 : (d < 7 ? 4 : 5);
    // Shade gap shrinks with difficulty: 0.22 → 0.14 → 0.09 → 0.06.
    final delta = d < 3
        ? 0.22
        : d < 7
            ? 0.14
            : d < 12
                ? 0.09
                : 0.06;

    _baseColor = _palette[_random.nextInt(_palette.length)];
    final hsl = HSLColor.fromColor(_baseColor);
    _oddColor = hsl
        .withLightness((hsl.lightness + delta).clamp(0.0, 1.0))
        .toColor();
    _oddIndex = _random.nextInt(_gridSize * _gridSize);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GameShell(
      unit: unitBySkillId(skillId),
      round: round,
      totalRounds: totalRounds,
      combo: combo,
      feedback: feedback,
      child: Column(
        children: [
          Text('Find the odd one out!', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'One tile is a different shade',
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          AspectRatio(
            aspectRatio: 1,
            child: GridView.count(
              crossAxisCount: _gridSize,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (var i = 0; i < _gridSize * _gridSize; i++)
                  GestureDetector(
                    onTap: roundLocked ? null : () => answer(i == _oddIndex),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: i == _oddIndex ? _oddColor : _baseColor,
                        borderRadius: BorderRadius.circular(12),
                        border: roundLocked && i == _oddIndex
                            ? Border.all(
                                color: feedback == AnswerFeedback.correct
                                    ? AppColors.greenDark
                                    : AppColors.red,
                                width: 4,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
