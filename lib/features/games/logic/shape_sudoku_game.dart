import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

typedef _Cell = ({int shape, int color});

const _shapes = <IconData>[
  Icons.circle,
  Icons.square_rounded,
  Icons.star_rounded,
  Icons.change_history_rounded,
  Icons.favorite_rounded,
];

const _palette = <Color>[
  AppColors.primary,
  AppColors.skyBlue,
  AppColors.green,
  AppColors.amber,
  AppColors.red,
];

/// Matrix reasoning (Raven's-style): a 3×3 grid follows row/column
/// rules — find the missing piece. A true IQ-test format.
class ShapeSudokuGame extends ConsumerStatefulWidget {
  const ShapeSudokuGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<ShapeSudokuGame> createState() => _ShapeSudokuGameState();
}

class _ShapeSudokuGameState extends ConsumerState<ShapeSudokuGame>
    with GameRunner<ShapeSudokuGame> {
  final _random = Random();

  late List<_Cell?> _grid; // 9 cells, one null (the hole)
  late int _holeIndex;
  late _Cell _correct;
  late List<_Cell> _options;
  _Cell? _selected;

  @override
  String get gameId => 'shape-sudoku';

  @override
  String get skillId => 'logic';

  @override
  int get totalRounds => 8;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);

    // Pick 3 distinct shapes and 3 distinct colors.
    final shapeIds = List.generate(_shapes.length, (i) => i)
      ..shuffle(_random);
    final colorIds = List.generate(_palette.length, (i) => i)
      ..shuffle(_random);
    final shapes = shapeIds.take(3).toList();
    final colors = colorIds.take(3).toList();

    // Latin square: every row and column holds each shape exactly once.
    // Easy: color fixed per row. Hard: colors form their own latin square.
    _Cell cellAt(int r, int c) => (
          shape: shapes[(r + c) % 3],
          color: d < 5 ? colors[r] : colors[(r + 2 * c) % 3],
        );

    _holeIndex = _random.nextInt(9);
    _grid = List.generate(9, (i) {
      if (i == _holeIndex) return null;
      return cellAt(i ~/ 3, i % 3);
    });
    _correct = cellAt(_holeIndex ~/ 3, _holeIndex % 3);

    final options = <_Cell>{_correct};
    while (options.length < 4) {
      options.add((
        shape: shapes[_random.nextInt(3)],
        color: colors[_random.nextInt(3)],
      ));
    }
    _options = options.toList()..shuffle(_random);
    _selected = null;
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Complete the puzzle!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Every row and column needs all 3 shapes',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          Center(
            child: SizedBox(
              width: 240,
              height: 240,
              child: GridView.count(
                crossAxisCount: 3,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (var i = 0; i < 9; i++)
                    _GridCell(
                      cell: i == _holeIndex && roundLocked
                          ? _correct
                          : _grid[i],
                      isHole: i == _holeIndex,
                      good: feedback == AnswerFeedback.correct,
                      locked: roundLocked,
                    ),
                ],
              ),
            ),
          ),
          const Spacer(),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (final option in _options)
                GestureDetector(
                  onTap: roundLocked
                      ? null
                      : () {
                          setState(() => _selected = option);
                          answer(option == _correct);
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _optionBorder(option), width: 2),
                      boxShadow: [
                        BoxShadow(
                            color: _optionBorder(option),
                            offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Icon(_shapes[option.shape],
                        color: _palette[option.color], size: 30),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _optionBorder(_Cell option) {
    if (!roundLocked) return AppColors.border;
    if (option == _correct) return AppColors.green;
    if (option == _selected) return AppColors.red;
    return AppColors.border;
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.cell,
    required this.isHole,
    required this.good,
    required this.locked,
  });

  final _Cell? cell;
  final bool isHole;
  final bool good;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final highlight = isHole && locked;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: isHole && !locked ? AppColors.primaryLight : AppColors.divider,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? (good ? AppColors.green : AppColors.red)
              : (isHole ? AppColors.primary : AppColors.border),
          width: isHole ? 2 : 1,
        ),
      ),
      child: cell == null
          ? const Center(
              child: Text('?',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary)),
            )
          : Icon(_shapes[cell!.shape], color: _palette[cell!.color], size: 32),
    );
  }
}
