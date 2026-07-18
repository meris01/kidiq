import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// A pattern token: shape index + color index. Records give us ==.
typedef _Token = ({int shape, int color});

const _shapes = <IconData>[
  Icons.circle,
  Icons.square_rounded,
  Icons.star_rounded,
  Icons.change_history_rounded,
  Icons.favorite_rounded,
];

const _colors = <Color>[
  AppColors.primary,
  AppColors.skyBlue,
  AppColors.green,
  AppColors.amber,
  AppColors.red,
];

/// Logic training: "what comes next?" sequence puzzles.
/// Difficulty ramps from ABAB to ABC to AABB motifs.
class PatternGame extends ConsumerStatefulWidget {
  const PatternGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<PatternGame> createState() => _PatternGameState();
}

class _PatternGameState extends ConsumerState<PatternGame>
    with GameRunner<PatternGame> {
  final _random = Random();

  late List<_Token> _sequence;
  late _Token _correct;
  late List<_Token> _options;
  _Token? _selected;

  @override
  String get gameId => 'pattern';

  @override
  String get skillId => 'logic';

  @override
  int get totalRounds => 8;

  @override
  int get tier => widget.tier;

  _Token _randomToken() =>
      (shape: _random.nextInt(_shapes.length), color: _random.nextInt(_colors.length));

  @override
  void setupRound(int roundIndex) {
    // Motif: ABAB → ABC → AABB, arriving sooner in higher worlds.
    final d = difficulty(roundIndex);
    final List<int> motifShape;
    if (d < 3) {
      motifShape = [0, 1]; // AB
    } else if (d < 6) {
      motifShape = [0, 1, 2]; // ABC
    } else if (d < 10) {
      motifShape = [0, 0, 1, 1]; // AABB
    } else {
      motifShape = [0, 1, 1, 2]; // ABBC — the tricky one
    }

    // Pick distinct tokens for the motif letters.
    final letters = <_Token>{};
    while (letters.length < motifShape.reduce(max) + 1) {
      letters.add(_randomToken());
    }
    final motif = motifShape.map(letters.elementAt).toList();

    // Show two full cycles plus a bit, then ask for the next item.
    final shownLength = motif.length * 2 + (roundIndex.isEven ? 0 : 1);
    _sequence =
        List.generate(shownLength, (i) => motif[i % motif.length]);
    _correct = motif[shownLength % motif.length];

    // Options: the answer + 3 distinct distractors.
    final options = <_Token>{_correct};
    while (options.length < 4) {
      options.add(_randomToken());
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
          Text('What comes next?', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final token in _sequence) _TokenChip(token: token),
              _MysteryChip(
                revealed: roundLocked ? _correct : null,
                good: feedback == AnswerFeedback.correct,
              ),
            ],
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
                _OptionCard(
                  token: option,
                  state: _optionState(option),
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

  _OptionState _optionState(_Token option) {
    if (!roundLocked) return _OptionState.idle;
    if (option == _correct) return _OptionState.correct;
    if (option == _selected) return _OptionState.wrong;
    return _OptionState.idle;
  }
}

class _TokenChip extends StatelessWidget {
  const _TokenChip({required this.token});

  final _Token token;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(_shapes[token.shape], color: _colors[token.color], size: 30),
    );
  }
}

class _MysteryChip extends StatelessWidget {
  const _MysteryChip({required this.revealed, required this.good});

  final _Token? revealed;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final token = revealed;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: token == null
            ? AppColors.primaryLight
            : (good
                ? AppColors.green.withValues(alpha: 0.15)
                : AppColors.red.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: token == null
              ? AppColors.primary
              : (good ? AppColors.green : AppColors.red),
          width: 2,
        ),
      ),
      child: token == null
          ? const Center(
              child: Text(
                '?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            )
          : Icon(_shapes[token.shape], color: _colors[token.color], size: 30),
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.token,
    required this.state,
    required this.onTap,
  });

  final _Token token;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (state) {
      _OptionState.idle => AppColors.border,
      _OptionState.correct => AppColors.green,
      _OptionState.wrong => AppColors.red,
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(color: borderColor, offset: const Offset(0, 3)),
          ],
        ),
        child: Icon(_shapes[token.shape], color: _colors[token.color], size: 36),
      ),
    );
  }
}
