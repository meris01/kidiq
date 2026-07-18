import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// Math training: quick arithmetic with 4 answer options.
/// Addition → subtraction → multiplication as rounds progress.
class MathSprintGame extends ConsumerStatefulWidget {
  const MathSprintGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<MathSprintGame> createState() => _MathSprintGameState();
}

class _MathSprintGameState extends ConsumerState<MathSprintGame>
    with GameRunner<MathSprintGame> {
  final _random = Random();

  late String _question;
  late int _correct;
  late List<int> _options;
  int? _selected;

  @override
  String get gameId => 'math-sprint';

  @override
  String get skillId => 'math';

  @override
  int get totalRounds => 10;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    // Numbers grow with the world tier.
    final span = 15 + widget.tier * 10;
    final int a, b;
    final String op;
    if (d < 3) {
      a = _random.nextInt(span) + 2;
      b = _random.nextInt(span) + 2;
      op = '+';
      _correct = a + b;
    } else if (d < 6) {
      a = _random.nextInt(span * 2) + 10;
      b = _random.nextInt(a - 1) + 1;
      op = '−';
      _correct = a - b;
    } else {
      a = _random.nextInt(8 + widget.tier) + 2;
      b = _random.nextInt(8 + widget.tier) + 2;
      op = '×';
      _correct = a * b;
    }
    _question = '$a $op $b = ?';

    final options = <int>{_correct};
    while (options.length < 4) {
      final offset = _random.nextInt(10) + 1;
      final wrong =
          _random.nextBool() ? _correct + offset : _correct - offset;
      if (wrong >= 0) options.add(wrong);
    }
    _options = options.toList()..shuffle(_random);
    _selected = null;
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Solve it!',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36),
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              _question,
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall,
            ),
          ),
          const Spacer(),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.1,
            children: [
              for (final option in _options)
                _AnswerCard(
                  value: option,
                  color: _cardColor(option),
                  onTap: roundLocked
                      ? null
                      : () {
                          setState(() => _selected = option);
                          answer(option == _correct);
                        },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _cardColor(int option) {
    if (!roundLocked) return AppColors.border;
    if (option == _correct) return AppColors.green;
    if (option == _selected) return AppColors.red;
    return AppColors.border;
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.value,
    required this.color,
    required this.onTap,
  });

  final int value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          border: Border.all(color: color, width: 2),
          boxShadow: [BoxShadow(color: color, offset: const Offset(0, 3))],
        ),
        child: Text(
          '$value',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
