import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// Number sense: two sides — dots or expressions — tap the bigger one.
class QuickCompareGame extends ConsumerStatefulWidget {
  const QuickCompareGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<QuickCompareGame> createState() => _QuickCompareGameState();
}

class _QuickCompareGameState extends ConsumerState<QuickCompareGame>
    with GameRunner<QuickCompareGame> {
  final _random = Random();

  late int _leftValue, _rightValue;
  late String _leftLabel, _rightLabel;
  late bool _dotsMode;
  int? _tappedSide; // 0 = left, 1 = right

  @override
  String get gameId => 'quick-compare';

  @override
  String get skillId => 'math';

  @override
  int get totalRounds => 10;

  @override
  int get tier => widget.tier;

  (int, String) _expression(int d) {
    if (d < 6) {
      final v = _random.nextInt(9) + 1;
      return (v, '$v');
    }
    // Small expression the kid must evaluate mentally.
    final a = _random.nextInt(9) + 1;
    final b = _random.nextInt(9) + 1;
    return _random.nextBool()
        ? (a + b, '$a + $b')
        : (a * b, '$a × $b');
  }

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    _dotsMode = d < 4;
    _tappedSide = null;

    if (_dotsMode) {
      // Count the dots — values kept close so it needs real counting.
      _leftValue = _random.nextInt(7) + 2;
      do {
        _rightValue = _leftValue + _random.nextInt(5) - 2;
      } while (_rightValue == _leftValue || _rightValue < 1);
      _leftLabel = '';
      _rightLabel = '';
    } else {
      var left = _expression(d);
      var right = _expression(d);
      while (right.$1 == left.$1) {
        right = _expression(d);
      }
      _leftValue = left.$1;
      _leftLabel = left.$2;
      _rightValue = right.$1;
      _rightLabel = right.$2;
    }
  }

  void _tap(int side) {
    if (roundLocked) return;
    setState(() => _tappedSide = side);
    final tappedValue = side == 0 ? _leftValue : _rightValue;
    final otherValue = side == 0 ? _rightValue : _leftValue;
    answer(tappedValue > otherValue);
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
          Text('Which side is bigger?',
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            _dotsMode ? 'Count the dots!' : 'Work it out, then tap!',
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: _SideCard(
                  value: _leftValue,
                  label: _leftLabel,
                  dots: _dotsMode,
                  color: unit.color,
                  border: _borderFor(0),
                  onTap: () => _tap(0),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('VS',
                    style: theme.textTheme.titleLarge!
                        .copyWith(color: AppColors.lockedIcon)),
              ),
              Expanded(
                child: _SideCard(
                  value: _rightValue,
                  label: _rightLabel,
                  dots: _dotsMode,
                  color: unit.color,
                  border: _borderFor(1),
                  onTap: () => _tap(1),
                ),
              ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Color _borderFor(int side) {
    if (!roundLocked) return AppColors.border;
    final sideValue = side == 0 ? _leftValue : _rightValue;
    final otherValue = side == 0 ? _rightValue : _leftValue;
    if (sideValue > otherValue) return AppColors.green;
    if (_tappedSide == side) return AppColors.red;
    return AppColors.border;
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.value,
    required this.label,
    required this.dots,
    required this.color,
    required this.border,
    required this.onTap,
  });

  final int value;
  final String label;
  final bool dots;
  final Color color;
  final Color border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 220,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 3),
          boxShadow: [BoxShadow(color: border, offset: const Offset(0, 4))],
        ),
        child: dots
            ? Center(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < value; i++)
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              )
            : Center(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
      ),
    );
  }
}
