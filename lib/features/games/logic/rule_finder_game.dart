import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

typedef _Item = ({int shape, int color});

const _shapes = <IconData>[
  Icons.circle,
  Icons.square_rounded,
  Icons.star_rounded,
  Icons.change_history_rounded,
  Icons.favorite_rounded,
  Icons.hexagon_rounded,
];

const _palette = <Color>[
  AppColors.primary,
  AppColors.skyBlue,
  AppColors.green,
  AppColors.amber,
  AppColors.red,
];

enum _Rule { sameShape, sameColor }

/// Inductive reasoning: three items share a hidden rule (same shape or
/// same color) — figure it out and pick who belongs to the family.
class RuleFinderGame extends ConsumerStatefulWidget {
  const RuleFinderGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<RuleFinderGame> createState() => _RuleFinderGameState();
}

class _RuleFinderGameState extends ConsumerState<RuleFinderGame>
    with GameRunner<RuleFinderGame> {
  final _random = Random();

  late _Rule _rule;
  late List<_Item> _family;
  late _Item _correct;
  late List<_Item> _options;
  _Item? _selected;

  @override
  String get gameId => 'rule-finder';

  @override
  String get skillId => 'logic';

  @override
  int get totalRounds => 8;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    _rule = _random.nextBool() ? _Rule.sameShape : _Rule.sameColor;

    final ruleShape = _random.nextInt(_shapes.length);
    final ruleColor = _random.nextInt(_palette.length);

    _Item familyMember() => _rule == _Rule.sameShape
        ? (shape: ruleShape, color: _random.nextInt(_palette.length))
        : (shape: _random.nextInt(_shapes.length), color: ruleColor);

    bool follows(_Item item) => _rule == _Rule.sameShape
        ? item.shape == ruleShape
        : item.color == ruleColor;

    final family = <_Item>{};
    while (family.length < 3) {
      family.add(familyMember());
    }
    _family = family.toList();

    _correct = familyMember();
    while (_family.contains(_correct)) {
      _correct = familyMember();
    }

    final options = <_Item>{_correct};
    while (options.length < 4) {
      final imposter = (
        shape: _random.nextInt(_shapes.length),
        color: _random.nextInt(_palette.length),
      );
      if (!follows(imposter)) options.add(imposter);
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
          Text('Find the family rule!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'These three belong together. Who else fits?',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          // The family
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final item in _family)
                  Icon(_shapes[item.shape],
                      color: _palette[item.color], size: 44),
                if (roundLocked && feedback == AnswerFeedback.correct)
                  Icon(_shapes[_correct.shape],
                      color: _palette[_correct.color], size: 44)
                else
                  const Text('?',
                      style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
              ],
            ),
          ),
          const Spacer(),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.9,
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
                    child: Icon(_shapes[option.shape],
                        color: _palette[option.color], size: 36),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _optionBorder(_Item option) {
    if (!roundLocked) return AppColors.border;
    if (option == _correct) return AppColors.green;
    if (option == _selected) return AppColors.red;
    return AppColors.border;
  }
}
