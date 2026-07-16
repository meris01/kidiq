import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duo_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../models/lesson_path.dart';

/// Big banner for the world the kid is currently playing.
class WorldHeader extends StatelessWidget {
  const WorldHeader({super.key, required this.section});

  final WorldSection section;

  @override
  Widget build(BuildContext context) {
    final world = section.world;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: world.color,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: world.edgeColor, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(world.emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WORLD ${section.worldIndex + 1}',
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      world.name,
                      style: theme.textTheme.headlineMedium!
                          .copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            world.tagline,
            style: theme.textTheme.bodyMedium!
                .copyWith(color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ProgressBar(
                  value: section.completedCount / section.totalCount,
                  color: Colors.white,
                  backgroundColor: Colors.black.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${section.completedCount}/${section.totalCount}',
                style: theme.textTheme.labelLarge!
                    .copyWith(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact card for a world that's already conquered.
class WorldDoneCard extends StatelessWidget {
  const WorldDoneCard({super.key, required this.section});

  final WorldSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DuoCard(
      child: Row(
        children: [
          Text(section.world.emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(section.world.name,
                style: theme.textTheme.titleMedium),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'DONE ✓',
              style: theme.textTheme.labelMedium!
                  .copyWith(color: AppColors.greenDark),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact card for a world that isn't unlocked yet.
class WorldLockedCard extends StatelessWidget {
  const WorldLockedCard({super.key, required this.section});

  final WorldSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previous = section.worldIndex == 0
        ? ''
        : kWorlds[section.worldIndex - 1].name;

    return DuoCard(
      child: Row(
        children: [
          Opacity(
            opacity: 0.4,
            child: Text(section.world.emoji,
                style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(section.world.name,
                    style: theme.textTheme.titleMedium!
                        .copyWith(color: AppColors.textSecondary)),
                Text(
                  'Finish $previous to unlock!',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.lock_rounded, color: AppColors.lockedIcon),
        ],
      ),
    );
  }
}
