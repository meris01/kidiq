import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/haptics.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/hearts_counter.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../models/lesson_path.dart';
import '../../../services/progress_provider.dart';

/// Shared chrome for every game: quit button, round progress bar,
/// combo chip, hearts — plus a floating praise banner when the combo
/// hits milestones (mascot cheering the kid on).
class GameShell extends ConsumerStatefulWidget {
  const GameShell({
    super.key,
    required this.unit,
    required this.round,
    required this.totalRounds,
    required this.combo,
    required this.child,
    this.feedback = AnswerFeedback.none,
    this.bossMode = false,
  });

  final LessonUnit unit;

  /// 1-based current round.
  final int round;
  final int totalRounds;
  final int combo;
  final Widget child;

  /// Current round feedback — a wrong answer shakes the play area.
  final AnswerFeedback feedback;
  final bool bossMode;

  @override
  ConsumerState<GameShell> createState() => _GameShellState();
}

class _GameShellState extends ConsumerState<GameShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  static const _praise = {
    3: 'Great! 🎉',
    5: 'On fire! 🔥',
    8: 'Incredible! ⚡',
    10: 'UNSTOPPABLE! 🚀',
  };

  String? _praiseText;
  Timer? _praiseTimer;

  @override
  void didUpdateWidget(GameShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.combo != oldWidget.combo &&
        _praise.containsKey(widget.combo)) {
      _praiseTimer?.cancel();
      setState(() => _praiseText = _praise[widget.combo]);
      _praiseTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _praiseText = null);
      });
    }
    if (widget.feedback == AnswerFeedback.wrong &&
        oldWidget.feedback != AnswerFeedback.wrong) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _praiseTimer?.cancel();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hearts = ref.watch(playerProgressProvider.select((p) => p.hearts));
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (widget.bossMode)
              Container(
                width: double.infinity,
                color: AppColors.amber.withValues(alpha: 0.15),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  '👑  BOSS CHALLENGE — DOUBLE XP  👑',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: AppColors.amberDark,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.lockedIcon, size: 30),
                    onPressed: () => _confirmQuit(context),
                  ),
                  Expanded(
                    child: ProgressBar(
                      value: (widget.round - 1) / widget.totalRounds,
                      color:
                          widget.bossMode ? AppColors.amber : widget.unit.color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (widget.combo >= 2)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '🔥 x${widget.combo}',
                        style: theme.textTheme.labelLarge!
                            .copyWith(color: AppColors.amberDark),
                      ),
                    )
                  else
                    HeartsCounter(hearts: hearts, size: 22),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: _shake,
                    builder: (context, child) {
                      final t = _shake.value;
                      final dx =
                          math.sin(t * math.pi * 4) * 9 * (1 - t);
                      return Transform.translate(
                          offset: Offset(dx, 0), child: child);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      child: widget.child,
                    ),
                  ),
                  // Floating praise banner on combo milestones.
                  Positioned(
                    top: 4,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 250),
                        opacity: _praiseText == null ? 0 : 1,
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 250),
                          scale: _praiseText == null ? 0.7 : 1,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: const [
                                  BoxShadow(
                                    color: AppColors.primaryDark,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                _praiseText ?? '',
                                style: theme.textTheme.titleMedium!
                                    .copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmQuit(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Quit this game?'),
        content: const Text("You'll lose this session's progress."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('KEEP PLAYING'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/home');
            },
            child: const Text(
              'QUIT',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }
}

/// Feedback state for answered rounds, shared by all games.
enum AnswerFeedback { none, correct, wrong }

/// Standard haptic + timing when a round is answered.
Future<void> playFeedback(AnswerFeedback feedback) async {
  if (feedback == AnswerFeedback.correct) {
    AppHaptics.success();
  } else {
    AppHaptics.medium();
  }
  await Future<void>.delayed(const Duration(milliseconds: 750));
}
