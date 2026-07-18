import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sounds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bouncy.dart';
import '../../../core/widgets/duo_button.dart';
import '../../../core/widgets/duo_card.dart';
import '../../../core/widgets/mascot.dart';
import '../../../core/widgets/pop_in.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../models/lesson_path.dart';
import '../../../models/session_result.dart';

/// Shown after every game session. All stats are already written to
/// Hive by SessionService before this screen is pushed.
class SessionCompleteScreen extends StatefulWidget {
  const SessionCompleteScreen({super.key, required this.result});

  final SessionResult result;

  @override
  State<SessionCompleteScreen> createState() => _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends State<SessionCompleteScreen>
    with SingleTickerProviderStateMixin {
  late final ConfettiController _confetti =
      ConfettiController(duration: const Duration(seconds: 2));

  late final AnimationController _flamePulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    lowerBound: 0.85,
    upperBound: 1.25,
  );

  var _chestOpened = false;

  @override
  void initState() {
    super.initState();
    _confetti.play();
    AppSounds.fanfare();
    if (widget.result.streakExtended) {
      _flamePulse.repeat(reverse: true);
    }
    if (widget.result.newSkillLevel != null) {
      Future<void>.delayed(
          const Duration(milliseconds: 900), AppSounds.levelUp);
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    _flamePulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final theme = Theme.of(context);
    final unit = unitBySkillId(result.skillId);

    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  const Bouncy(child: Mascot(size: 120)),
                  const SizedBox(height: 8),
                  Text(
                    result.isBoss && result.accuracy >= 0.5
                        ? 'Boss defeated! 👑'
                        : result.accuracy >= 0.8
                            ? 'Amazing job! 🎉'
                            : (result.accuracy >= 0.5
                                ? 'Great effort! 💪'
                                : 'Keep practicing! 🌱'),
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 20),

                  // XP count-up + accuracy ring
                  Row(
                    children: [
                      Expanded(
                        child: DuoCard(
                          child: Column(
                            children: [
                              Text(
                                  result.isBoss
                                      ? 'XP (DOUBLE!)'
                                      : 'XP EARNED',
                                  style: theme.textTheme.labelSmall!
                                      .copyWith(letterSpacing: 1.2)),
                              const SizedBox(height: 8),
                              TweenAnimationBuilder<int>(
                                duration: const Duration(milliseconds: 1000),
                                curve: Curves.easeOutCubic,
                                tween:
                                    IntTween(begin: 0, end: result.xpEarned),
                                builder: (context, value, _) => Text(
                                  '+$value',
                                  style: theme.textTheme.displaySmall!
                                      .copyWith(color: AppColors.amberDark),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '💎 +${result.gemsEarned}',
                                style: theme.textTheme.labelLarge!.copyWith(
                                    color: AppColors.skyBlueDark),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DuoCard(
                          child: Column(
                            children: [
                              Text('ACCURACY',
                                  style: theme.textTheme.labelSmall!
                                      .copyWith(letterSpacing: 1.2)),
                              const SizedBox(height: 8),
                              _AccuracyRing(
                                accuracy: result.accuracy,
                                label:
                                    '${result.correctCount}/${result.totalCount}',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Surprise chest — tap to open!
                  if (result.chestGems > 0) ...[
                    PopIn(
                      delay: const Duration(milliseconds: 400),
                      child: GestureDetector(
                        onTap: _chestOpened
                            ? null
                            : () {
                                AppSounds.chest();
                                setState(() => _chestOpened = true);
                              },
                        child: DuoCard(
                          child: Row(
                            children: [
                              _chestOpened
                                  ? const Text('🎉',
                                      style: TextStyle(fontSize: 40))
                                  : const Bouncy(
                                      dy: 4,
                                      child: Text('🎁',
                                          style: TextStyle(fontSize: 40)),
                                    ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _chestOpened
                                          ? 'You found ${result.chestGems} gems!'
                                          : 'Surprise chest!',
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    Text(
                                      _chestOpened
                                          ? 'Added to your gems 💎'
                                          : 'Tap to open it!',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (_chestOpened)
                                Text(
                                  '+${result.chestGems} 💎',
                                  style: theme.textTheme.titleLarge!.copyWith(
                                      color: AppColors.skyBlueDark),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Level-up moment
                  if (result.newSkillLevel != null) ...[
                    PopIn(
                      delay: const Duration(milliseconds: 800),
                      child: DuoCard(
                        child: Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: unit.color.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.arrow_upward_rounded,
                                  color: unit.color, size: 30),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('LEVEL UP!',
                                      style: theme.textTheme.labelSmall!
                                          .copyWith(
                                              color: unit.color,
                                              letterSpacing: 1.2)),
                                  Text(
                                    '${unit.name} reached Level ${result.newSkillLevel}!',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  Text('Your brain is growing 🧠',
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Streak card
                  DuoCard(
                    child: Row(
                      children: [
                        ScaleTransition(
                          scale: result.streakExtended
                              ? _flamePulse
                              : const AlwaysStoppedAnimation(1),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppColors.amber,
                            size: 44,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Day ${result.streak} streak!',
                                style: theme.textTheme.titleLarge,
                              ),
                              Text(
                                result.streakBonusGems > 0
                                    ? 'Milestone bonus: +${result.streakBonusGems} 💎!'
                                    : result.streakExtended
                                        ? 'You extended your streak — keep it up!'
                                        : 'Come back tomorrow to keep it going!',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (result.comboMax >= 3)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '🔥 x${result.comboMax}',
                              style: theme.textTheme.labelLarge!
                                  .copyWith(color: AppColors.primary),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Daily goal reached — celebration + bonus
                  if (result.goalJustReached) ...[
                    const SizedBox(height: 12),
                    PopIn(
                      delay: const Duration(milliseconds: 600),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.green.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(AppSizes.cardRadius),
                          border:
                              Border.all(color: AppColors.green, width: 2),
                        ),
                        child: Row(
                          children: [
                            const Text('🏆', style: TextStyle(fontSize: 36)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Daily goal reached!',
                                      style: theme.textTheme.titleLarge),
                                  Text('Bonus: +15 💎 — see you tomorrow!',
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Badge reveal slides up
                  for (final badge in result.newBadges) ...[
                    const SizedBox(height: 12),
                    PopIn(
                      delay: const Duration(milliseconds: 1100),
                      child: DuoCard(
                        child: Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: badge.color.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(badge.icon,
                                  color: badge.color, size: 30),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('NEW BADGE!',
                                      style: theme.textTheme.labelSmall!
                                          .copyWith(
                                              color: badge.color,
                                              letterSpacing: 1.2)),
                                  Text(badge.name,
                                      style: theme.textTheme.titleLarge),
                                  Text(badge.description,
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Daily goal
                  DuoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.flag_rounded,
                                color: AppColors.skyBlue, size: 20),
                            const SizedBox(width: 8),
                            Text('Daily goal',
                                style: theme.textTheme.titleMedium),
                            const Spacer(),
                            Text(
                              '${result.minutesToday}/${result.goalMinutes} min today',
                              style: theme.textTheme.labelMedium!
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ProgressBar(
                          value: result.goalMinutes == 0
                              ? 0
                              : result.minutesToday / result.goalMinutes,
                          color: AppColors.skyBlue,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  DuoButton(
                    label: 'Continue',
                    onPressed: () => context.go('/home'),
                  ),
                ],
              ),
            ),
          ),
          // Confetti burst on entry
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 28,
            maxBlastForce: 24,
            minBlastForce: 8,
            emissionFrequency: 0.02,
            gravity: 0.25,
            colors: const [
              AppColors.primary,
              AppColors.amber,
              AppColors.skyBlue,
              AppColors.green,
              AppColors.red,
            ],
          ),
        ],
      ),
    );
  }
}

/// Circular ring that animates to the final accuracy percentage.
class _AccuracyRing extends StatelessWidget {
  const _AccuracyRing({required this.accuracy, required this.label});

  final double accuracy;
  final String label;

  Color get _color => accuracy >= 0.8
      ? AppColors.green
      : (accuracy >= 0.5 ? AppColors.amber : AppColors.red);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: accuracy),
      builder: (context, value, _) => SizedBox(
        width: 84,
        height: 84,
        child: CustomPaint(
          painter: _RingPainter(value: value, color: _color),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${(value * 100).round()}%',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge!
                      .copyWith(color: _color),
                ),
                Text(label,
                    style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = Offset.zero & size;
    final center = rect.deflate(stroke / 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.divider;
    canvas.drawArc(center, 0, math.pi * 2, false, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(center, -math.pi / 2, math.pi * 2 * value, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}
