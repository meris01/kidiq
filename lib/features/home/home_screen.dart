import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/gem_counter.dart';
import '../../core/widgets/hearts_counter.dart';
import '../../core/widgets/pop_in.dart';
import '../../core/widgets/streak_flame.dart';
import '../../core/widgets/xp_counter.dart';
import '../../models/lesson_path.dart';
import '../../services/progress_provider.dart';
import 'widgets/daily_chest_card.dart';
import 'widgets/lesson_path_section.dart';
import 'widgets/unit_banner.dart';
import 'widgets/world_header.dart';

/// Home: stats bar, daily chest, then the active world's winding path.
/// Completed worlds collapse to compact cards; future worlds show locked.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openNode(
    BuildContext context,
    WorldSection world,
    UnitSection unitSection,
    PathNode node,
  ) {
    context.push(
      '/game',
      extra: GameLaunchConfig(
        skillId: unitSection.unit.skillId,
        variant: node.gameVariant,
        worldTier: world.worldIndex,
        isBoss: node.isBoss,
      ),
    );
  }

  static const _greetings = [
    'Ready to train your brain today?',
    "Let's make your brain sparkle! ✨",
    'Professor Hoot is waiting for you!',
    'A little practice makes a BIG brain!',
    'Which game will you beat today?',
  ];

  String _subtitle(WidgetRef ref, int streak) {
    final stats = ref.watch(dailyStatsProvider);
    final goal = ref.watch(settingsProvider).dailyGoalMinutes;
    if (stats.minutesPlayed >= goal) {
      return "Daily goal done — you're a star today! ⭐";
    }
    if (streak >= 3) {
      return '$streak-day streak — keep the fire burning! 🔥';
    }
    return _greetings[
        DateTime.now().difference(DateTime(2026)).inDays %
            _greetings.length];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(playerProgressProvider);
    final worlds = ref.watch(worldPathProvider);
    final name = ref.watch(playerNameProvider) ?? 'buddy';
    final theme = Theme.of(context);

    return SafeArea(
      child: Column(
        children: [
          // Top stats bar
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.screenPadding,
              vertical: 10,
            ),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StreakFlame(
                  streak: progress.streak,
                  active: progress.streak > 0,
                ),
                GemCounter(gems: progress.gems),
                XpCounter(xp: progress.xp),
                HeartsCounter(hearts: progress.hearts),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.screenPadding,
                vertical: 20,
              ),
              children: [
                Text('Hi, $name! 👋', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  _subtitle(ref, progress.streak),
                  style: theme.textTheme.bodyLarge!
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                const DailyChestCard(),
                const SizedBox(height: 16),
                for (final world in worlds) ...[
                  if (world.isCompleted) ...[
                    WorldDoneCard(section: world),
                    const SizedBox(height: 12),
                  ] else if (world.isActive) ...[
                    PopIn(
                      playOnceId: 'world-${world.worldIndex}',
                      child: WorldHeader(section: world),
                    ),
                    const SizedBox(height: 20),
                    for (final unitSection in world.units) ...[
                      UnitBanner(
                        unitSection: unitSection,
                        onStart: unitSection.hasCurrent
                            ? () => _openNode(context, world, unitSection,
                                unitSection.currentNode!)
                            : null,
                      ),
                      LessonPathSection(
                        unitSection: unitSection,
                        onNodeTap: (node) =>
                            _openNode(context, world, unitSection, node),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ] else ...[
                    WorldLockedCard(section: world),
                    const SizedBox(height: 12),
                  ],
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
