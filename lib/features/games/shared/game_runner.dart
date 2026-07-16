import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sounds.dart';
import '../../../services/progress_provider.dart';
import 'game_shell.dart';

/// Common round/score/combo bookkeeping for all games.
///
/// A game screen mixes this in, calls [answer] for each round, and the
/// mixin advances rounds, tracks combo, plays feedback sounds, deducts
/// hearts on mistakes, and finishes the session (stats written to Hive)
/// before navigating to the session-complete screen.
mixin GameRunner<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get gameId;
  String get skillId;
  int get totalRounds;

  /// World tier (0-4) — raises difficulty; provided by the launch config.
  int get tier => 0;

  /// Boss sessions pay double XP and always drop a chest.
  bool get isBoss => false;

  /// Called when a new round should be generated.
  void setupRound(int roundIndex);

  /// Difficulty knob for generators: round index boosted by world tier.
  int difficulty(int roundIndex) => roundIndex + tier * 2;

  int round = 1;
  int correctCount = 0;
  int combo = 0;
  int comboMax = 0;
  AnswerFeedback feedback = AnswerFeedback.none;
  bool get roundLocked => feedback != AnswerFeedback.none;

  late final DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    setupRound(0);
  }

  /// Report the answer for the current round; handles everything else.
  Future<void> answer(bool correct) async {
    if (roundLocked) return;
    setState(() {
      feedback = correct ? AnswerFeedback.correct : AnswerFeedback.wrong;
      if (correct) {
        correctCount++;
        combo++;
        if (combo > comboMax) comboMax = combo;
        // Pitch rises with the combo — the tiny dopamine ladder.
        AppSounds.correct(combo: combo);
      } else {
        combo = 0;
        AppSounds.wrong();
        ref.read(playerProgressProvider.notifier).loseHeart();
      }
    });

    await playFeedback(feedback);
    if (!mounted) return;

    if (round >= totalRounds) {
      _finish();
      return;
    }
    setState(() {
      round++;
      feedback = AnswerFeedback.none;
      setupRound(round - 1);
    });
  }

  void _finish() {
    final result = ref.read(sessionServiceProvider).finishSession(
          gameId: gameId,
          skillId: skillId,
          correctCount: correctCount,
          totalCount: totalRounds,
          comboMax: comboMax,
          duration: DateTime.now().difference(_startedAt),
          worldTier: tier,
          isBoss: isBoss,
        );
    context.pushReplacement('/session-complete', extra: result);
  }
}
