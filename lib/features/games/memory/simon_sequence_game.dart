import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sounds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/lesson_path.dart';
import '../shared/game_runner.dart';
import '../shared/game_shell.dart';

/// Classic Simon: four musical pads flash a growing sequence —
/// watch, listen, and repeat it back.
class SimonSequenceGame extends ConsumerStatefulWidget {
  const SimonSequenceGame({super.key, this.tier = 0});

  final int tier;

  @override
  ConsumerState<SimonSequenceGame> createState() => _SimonSequenceGameState();
}

class _SimonSequenceGameState extends ConsumerState<SimonSequenceGame>
    with GameRunner<SimonSequenceGame> {
  static const _padColors = <Color>[
    AppColors.primary,
    AppColors.skyBlue,
    AppColors.green,
    AppColors.amber,
  ];

  final _random = Random();

  late List<int> _sequence;
  var _inputIndex = 0;
  var _showing = true;
  int? _litPad;
  int _roundToken = 0;

  @override
  String get gameId => 'simon';

  @override
  String get skillId => 'memory';

  @override
  int get totalRounds => 6;

  @override
  int get tier => widget.tier;

  @override
  void setupRound(int roundIndex) {
    final length = (2 + roundIndex + widget.tier).clamp(2, 9);
    _sequence = List.generate(length, (_) => _random.nextInt(4));
    _inputIndex = 0;
    _showing = true;
    _litPad = null;
    _playSequence(++_roundToken);
  }

  Future<void> _playSequence(int token) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    for (final pad in _sequence) {
      if (!mounted || token != _roundToken) return;
      setState(() => _litPad = pad);
      AppSounds.pad(pad);
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (!mounted || token != _roundToken) return;
      setState(() => _litPad = null);
      await Future<void>.delayed(const Duration(milliseconds: 160));
    }
    if (mounted && token == _roundToken) {
      setState(() => _showing = false);
    }
  }

  Future<void> _onPadTap(int pad) async {
    if (_showing || roundLocked) return;
    AppSounds.pad(pad);
    setState(() => _litPad = pad);
    Future<void>.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _litPad = null);
    });

    if (pad == _sequence[_inputIndex]) {
      _inputIndex++;
      if (_inputIndex == _sequence.length) answer(true);
    } else {
      answer(false);
    }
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
        children: [
          Text(
            _showing ? 'Watch and listen…' : 'Your turn — repeat it!',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _showing
                ? '${_sequence.length} steps'
                : '$_inputIndex/${_sequence.length} tapped',
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          AspectRatio(
            aspectRatio: 1,
            child: GridView.count(
              crossAxisCount: 2,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              children: [
                for (var i = 0; i < 4; i++)
                  GestureDetector(
                    onTap: () => _onPadTap(i),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 120),
                      scale: _litPad == i ? 1.06 : 1.0,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          color: _litPad == i
                              ? _padColors[i]
                              : _padColors[i].withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: _padColors[i],
                            width: 2,
                          ),
                          boxShadow: _litPad == i
                              ? [
                                  BoxShadow(
                                    color: _padColors[i]
                                        .withValues(alpha: 0.5),
                                    blurRadius: 18,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
