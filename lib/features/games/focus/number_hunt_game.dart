import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sounds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// Schulte-table attention training: tap the numbers in order,
/// as fast as you can, without slipping up.
class NumberHuntGame extends ConsumerStatefulWidget {
  const NumberHuntGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<NumberHuntGame> createState() => _NumberHuntGameState();
}

class _NumberHuntGameState extends ConsumerState<NumberHuntGame>
    with GameRunner<NumberHuntGame> {
  final _random = Random();

  late List<int> _numbers;
  late int _columns;
  var _next = 1;
  int? _wrongTap;

  @override
  String get gameId => 'number-hunt';

  @override
  String get skillId => 'focus';

  @override
  int get totalRounds => 6;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    final count = (6 + d).clamp(6, 16);
    _columns = count <= 6 ? 3 : (count <= 12 ? 3 : 4);
    _numbers = List.generate(count, (i) => i + 1)..shuffle(_random);
    _next = 1;
    _wrongTap = null;
  }

  void _onTap(int number, int index) {
    if (roundLocked) return;
    if (number == _next) {
      AppSounds.combo(_next);
      setState(() => _next++);
      if (_next > _numbers.length) answer(true);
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
          Text('Tap 1, 2, 3… in order!',
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Next: $_next',
            style: theme.textTheme.titleLarge!.copyWith(color: unit.color),
          ),
          const Spacer(),
          GridView.count(
            crossAxisCount: _columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (var i = 0; i < _numbers.length; i++)
                _NumberTile(
                  number: _numbers[i],
                  done: _numbers[i] < _next,
                  wrong: _wrongTap == i,
                  color: unit.color,
                  onTap: () => _onTap(_numbers[i], i),
                ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.number,
    required this.done,
    required this.wrong,
    required this.color,
    required this.onTap,
  });

  final int number;
  final bool done;
  final bool wrong;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: wrong
              ? AppColors.red
              : done
                  ? color
                  : AppColors.divider,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          '$number',
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                color: done || wrong ? Colors.white : AppColors.text,
              ),
        ),
      ),
    );
  }
}
