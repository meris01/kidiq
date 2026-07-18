import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// Memory training: a set of tiles lights up briefly — remember and
/// tap them all. One wrong tap fails the round. Grid and tile count
/// grow with the rounds.
class MemoryMatrixGame extends ConsumerStatefulWidget {
  const MemoryMatrixGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<MemoryMatrixGame> createState() => _MemoryMatrixGameState();
}

class _MemoryMatrixGameState extends ConsumerState<MemoryMatrixGame>
    with GameRunner<MemoryMatrixGame> {
  final _random = Random();

  late int _gridSize;
  late Set<int> _targets;
  final _found = <int>{};
  int? _wrongTap;
  bool _showing = true;

  /// Guards delayed phase switches against stale rounds.
  int _roundToken = 0;

  @override
  String get gameId => 'memory-matrix';

  @override
  String get skillId => 'memory';

  @override
  int get totalRounds => 8;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    _gridSize = d < 3 ? 3 : (d < 12 ? 4 : 5);
    final tileCount = (3 + d ~/ 3).clamp(3, 7);

    final cells = List.generate(_gridSize * _gridSize, (i) => i)
      ..shuffle(_random);
    _targets = cells.take(tileCount).toSet();
    _found.clear();
    _wrongTap = null;
    _showing = true;

    final token = ++_roundToken;
    Future<void>.delayed(const Duration(milliseconds: 1300), () {
      if (mounted && token == _roundToken) {
        setState(() => _showing = false);
      }
    });
  }

  void _onTapCell(int index) {
    if (_showing || roundLocked || _found.contains(index)) return;

    if (_targets.contains(index)) {
      setState(() => _found.add(index));
      if (_found.length == _targets.length) answer(true);
    } else {
      setState(() => _wrongTap = index);
      answer(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unit = unitBySkillId(skillId);

    return GameShell(
      unit: unit,
      round: round,
      totalRounds: totalRounds,
      combo: combo,
      feedback: feedback,
      child: Column(
        children: [
          Text(
            _showing ? 'Remember the tiles!' : 'Tap the tiles you saw!',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '${_targets.length} tiles',
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          AspectRatio(
            aspectRatio: 1,
            child: GridView.count(
              crossAxisCount: _gridSize,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (var i = 0; i < _gridSize * _gridSize; i++)
                  _MatrixTile(
                    color: _tileColor(i, unit),
                    onTap: () => _onTapCell(i),
                  ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Color _tileColor(int index, LessonUnit unit) {
    // Reveal phase (start of round) and reveal-on-fail both show targets.
    final reveal = _showing || feedback == AnswerFeedback.wrong;
    if (_wrongTap == index) return AppColors.red;
    if (_found.contains(index)) return unit.color;
    if (reveal && _targets.contains(index)) {
      return _showing ? unit.color : unit.color.withValues(alpha: 0.45);
    }
    return AppColors.divider;
  }
}

class _MatrixTile extends StatelessWidget {
  const _MatrixTile({required this.color, required this.onTap});

  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
      ),
    );
  }
}
