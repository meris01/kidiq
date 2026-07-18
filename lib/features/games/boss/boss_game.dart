import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

enum _BossRound { math, stroop, oddEmoji }

const _bossColors = <({String name, Color color})>[
  (name: 'VIOLET', color: AppColors.primary),
  (name: 'BLUE', color: AppColors.skyBlue),
  (name: 'GREEN', color: AppColors.green),
  (name: 'RED', color: AppColors.red),
];

const _bossEmoji = <String>['🍎', '🐶', '⚽', '🎈', '🍌', '🐱', '🚗', '⭐'];

/// Unit boss: a rapid-fire mix of every skill — double XP, guaranteed
/// chest, and the Boss Slayer badge line.
class BossGame extends ConsumerStatefulWidget {
  const BossGame({super.key, required this.skillId, this.tier = 0});

  /// The unit whose skill gets the XP.
  final String skillId;
  final int tier;

  @override
  ConsumerState<BossGame> createState() => _BossGameState();
}

class _BossGameState extends ConsumerState<BossGame>
    with GameRunner<BossGame> {
  final _random = Random();

  late _BossRound _type;

  // math round
  late String _question;
  late int _mathCorrect;
  late List<int> _mathOptions;
  int? _mathSelected;

  // stroop round
  late ({String name, Color color}) _word, _ink;
  late List<({String name, Color color})> _stroopOptions;
  ({String name, Color color})? _stroopSelected;

  // odd-emoji round
  late List<String> _emojiGrid;
  late int _oddIndex;
  int? _oddTapped;

  @override
  String get gameId => 'boss';

  @override
  String get skillId => widget.skillId;

  @override
  int get totalRounds => 10;

  @override
  int get tier => widget.tier;

  @override
  bool get isBoss => true;

  @override
  void setupRound(int roundIndex) {
    _type = _BossRound.values[_random.nextInt(_BossRound.values.length)];
    switch (_type) {
      case _BossRound.math:
        final span = 12 + widget.tier * 8;
        final a = _random.nextInt(span) + 2;
        final b = _random.nextInt(span) + 2;
        if (_random.nextBool()) {
          _question = '$a + $b = ?';
          _mathCorrect = a + b;
        } else {
          final big = max(a, b);
          final small = min(a, b);
          _question = '$big − $small = ?';
          _mathCorrect = big - small;
        }
        final options = <int>{_mathCorrect};
        while (options.length < 4) {
          final wrong = _mathCorrect + _random.nextInt(9) - 4;
          if (wrong >= 0) options.add(wrong);
        }
        _mathOptions = options.toList()..shuffle(_random);
        _mathSelected = null;

      case _BossRound.stroop:
        _word = _bossColors[_random.nextInt(_bossColors.length)];
        do {
          _ink = _bossColors[_random.nextInt(_bossColors.length)];
        } while (_ink == _word);
        _stroopOptions = List.of(_bossColors)..shuffle(_random);
        _stroopSelected = null;

      case _BossRound.oddEmoji:
        final base = _bossEmoji[_random.nextInt(_bossEmoji.length)];
        String odd;
        do {
          odd = _bossEmoji[_random.nextInt(_bossEmoji.length)];
        } while (odd == base);
        _emojiGrid = List.filled(9, base);
        _oddIndex = _random.nextInt(9);
        _emojiGrid[_oddIndex] = odd;
        _oddTapped = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GameShell(
      unit: unitBySkillId(widget.skillId),
      round: round,
      totalRounds: totalRounds,
      combo: combo,
      feedback: feedback,
      bossMode: true,
      child: switch (_type) {
        _BossRound.math => _buildMath(theme),
        _BossRound.stroop => _buildStroop(theme),
        _BossRound.oddEmoji => _buildOddEmoji(theme),
      },
    );
  }

  Widget _buildMath(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Quick math!',
            textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
        const Spacer(),
        Text(_question,
            textAlign: TextAlign.center, style: theme.textTheme.displaySmall),
        const Spacer(),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.1,
          children: [
            for (final option in _mathOptions)
              GestureDetector(
                onTap: roundLocked
                    ? null
                    : () {
                        setState(() => _mathSelected = option);
                        answer(option == _mathCorrect);
                      },
                child: _bossCard(
                  border: !roundLocked
                      ? AppColors.border
                      : option == _mathCorrect
                          ? AppColors.green
                          : option == _mathSelected
                              ? AppColors.red
                              : AppColors.border,
                  child:
                      Text('$option', style: theme.textTheme.headlineSmall),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStroop(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Tap the COLOR you SEE',
            textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
        const Spacer(),
        Text(
          _word.name,
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall!
              .copyWith(color: _ink.color, letterSpacing: 2),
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
            for (final option in _stroopOptions)
              GestureDetector(
                onTap: roundLocked
                    ? null
                    : () {
                        setState(() => _stroopSelected = option);
                        answer(option == _ink);
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: option.color,
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                    border: Border.all(
                      width: 3,
                      color: !roundLocked
                          ? Colors.transparent
                          : option == _ink
                              ? AppColors.greenDark
                              : option == _stroopSelected
                                  ? AppColors.redDark
                                  : Colors.transparent,
                    ),
                  ),
                  child: Text(option.name,
                      style: theme.textTheme.titleMedium!
                          .copyWith(color: Colors.white)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildOddEmoji(ThemeData theme) {
    return Column(
      children: [
        Text('Find the odd one!',
            textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
        const Spacer(),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (var i = 0; i < 9; i++)
              GestureDetector(
                onTap: roundLocked
                    ? null
                    : () {
                        setState(() => _oddTapped = i);
                        answer(i == _oddIndex);
                      },
                child: _bossCard(
                  border: !roundLocked
                      ? AppColors.border
                      : i == _oddIndex
                          ? AppColors.green
                          : i == _oddTapped
                              ? AppColors.red
                              : AppColors.border,
                  child: Text(_emojiGrid[i],
                      style: const TextStyle(fontSize: 34)),
                ),
              ),
          ],
        ),
        const Spacer(),
      ],
    );
  }

  Widget _bossCard({required Color border, required Widget child}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: border, width: 2),
        boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
      ),
      child: child,
    );
  }
}
