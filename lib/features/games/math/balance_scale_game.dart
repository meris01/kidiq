import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// Algebraic thinking: the scale must balance — find the missing number.
class BalanceScaleGame extends ConsumerStatefulWidget {
  const BalanceScaleGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<BalanceScaleGame> createState() => _BalanceScaleGameState();
}

class _BalanceScaleGameState extends ConsumerState<BalanceScaleGame>
    with GameRunner<BalanceScaleGame> {
  final _random = Random();

  late String _left; // e.g. '7 + ?'
  late String _right; // e.g. '12'
  late int _correct;
  late List<int> _options;
  int? _selected;

  @override
  String get gameId => 'balance-scale';

  @override
  String get skillId => 'math';

  @override
  int get totalRounds => 10;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    final span = 10 + widget.tier * 8;

    if (d < 4) {
      // a + ? = c
      final a = _random.nextInt(span) + 1;
      _correct = _random.nextInt(span) + 1;
      _left = '$a + ?';
      _right = '${a + _correct}';
    } else if (d < 8) {
      // ? − b = c
      final b = _random.nextInt(span) + 1;
      final c = _random.nextInt(span) + 1;
      _correct = b + c;
      _left = '? − $b';
      _right = '$c';
    } else {
      // a × ? = c
      final a = _random.nextInt(7 + widget.tier) + 2;
      _correct = _random.nextInt(8) + 2;
      _left = '$a × ?';
      _right = '${a * _correct}';
    }

    final options = <int>{_correct};
    while (options.length < 4) {
      final wrong = _correct + _random.nextInt(9) - 4;
      if (wrong > 0) options.add(wrong);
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
          Text('Balance the scale!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall),
          const Spacer(),
          Row(
            children: [
              Expanded(child: _Pan(text: _left, color: unit.color)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    const Text('⚖️', style: TextStyle(fontSize: 44)),
                    Text('=', style: theme.textTheme.headlineMedium),
                  ],
                ),
              ),
              Expanded(child: _Pan(text: _right, color: unit.color)),
            ],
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
                GestureDetector(
                  onTap: roundLocked
                      ? null
                      : () {
                          setState(() => _selected = option);
                          answer(option == _correct);
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius:
                          BorderRadius.circular(AppSizes.cardRadius),
                      border:
                          Border.all(color: _optionBorder(option), width: 2),
                      boxShadow: [
                        BoxShadow(
                            color: _optionBorder(option),
                            offset: const Offset(0, 3)),
                      ],
                    ),
                    child:
                        Text('$option', style: theme.textTheme.headlineSmall),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _optionBorder(int option) {
    if (!roundLocked) return AppColors.border;
    if (option == _correct) return AppColors.green;
    if (option == _selected) return AppColors.red;
    return AppColors.border;
  }
}

class _Pan extends StatelessWidget {
  const _Pan({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(color: AppColors.text),
      ),
    );
  }
}
