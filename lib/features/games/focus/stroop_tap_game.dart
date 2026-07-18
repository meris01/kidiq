import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

typedef _NamedColor = ({String name, Color color});

const _stroopColors = <_NamedColor>[
  (name: 'VIOLET', color: AppColors.primary),
  (name: 'BLUE', color: AppColors.skyBlue),
  (name: 'GREEN', color: AppColors.green),
  (name: 'YELLOW', color: AppColors.amber),
  (name: 'RED', color: AppColors.red),
];

/// The Stroop effect: the word says one color, the ink shows another.
/// Tap the INK color — your brain has to override the reading reflex.
class StroopTapGame extends ConsumerStatefulWidget {
  const StroopTapGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<StroopTapGame> createState() => _StroopTapGameState();
}

class _StroopTapGameState extends ConsumerState<StroopTapGame>
    with GameRunner<StroopTapGame> {
  final _random = Random();

  late _NamedColor _word; // what the text says
  late _NamedColor _ink; // what color it's painted (the answer)
  late List<_NamedColor> _options;
  _NamedColor? _selected;

  @override
  String get gameId => 'stroop';

  @override
  String get skillId => 'focus';

  @override
  int get totalRounds => 10;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final d = difficulty(roundIndex);
    _word = _stroopColors[_random.nextInt(_stroopColors.length)];

    // Early rounds are sometimes congruent (word == ink) to lure the
    // reading reflex; later rounds are always conflicting.
    final congruent = d < 4 && _random.nextInt(3) == 0;
    if (congruent) {
      _ink = _word;
    } else {
      do {
        _ink = _stroopColors[_random.nextInt(_stroopColors.length)];
      } while (_ink == _word);
    }

    final options = <_NamedColor>{_ink};
    while (options.length < 4) {
      options.add(_stroopColors[_random.nextInt(_stroopColors.length)]);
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
          Text('Tap the COLOR you SEE',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            "Don't read the word — look at its color!",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              _word.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall!.copyWith(
                color: _ink.color,
                letterSpacing: 2,
              ),
            ),
          ),
          const Spacer(),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.4,
            children: [
              for (final option in _options)
                GestureDetector(
                  onTap: roundLocked
                      ? null
                      : () {
                          setState(() => _selected = option);
                          answer(option == _ink);
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: option.color,
                      borderRadius:
                          BorderRadius.circular(AppSizes.cardRadius),
                      border: Border.all(color: _optionBorder(option), width: 3),
                      boxShadow: [
                        BoxShadow(
                            color: _optionBorder(option) == AppColors.border
                                ? option.color.withValues(alpha: 0.5)
                                : _optionBorder(option),
                            offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Text(
                      option.name,
                      style: theme.textTheme.titleMedium!
                          .copyWith(color: Colors.white, letterSpacing: 1),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _optionBorder(_NamedColor option) {
    if (!roundLocked) return AppColors.border;
    if (option == _ink) return AppColors.greenDark;
    if (option == _selected) return AppColors.redDark;
    return AppColors.border;
  }
}
