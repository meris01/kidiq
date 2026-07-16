import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptics.dart';
import '../../core/sounds.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/duo_card.dart';
import '../../models/badge.dart';
import '../../services/progress_provider.dart';
import 'widgets/badge_sheet.dart';
import 'widgets/quest_card.dart';

/// Daily quests (reset at midnight) + the badge collection.
class QuestsScreen extends ConsumerWidget {
  const QuestsScreen({super.key});

  String _timeLeftLabel() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final left = midnight.difference(now);
    if (left.inHours >= 1) return '${left.inHours}h left';
    return '${left.inMinutes}m left';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Re-rolls quests if the app stayed open past midnight.
    ref.read(dailyStatsProvider.notifier).refreshDay();

    final quests = ref.watch(dailyQuestsProvider);
    final progress = ref.watch(playerProgressProvider);
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          Row(
            children: [
              Text('Daily Quests', style: theme.textTheme.headlineMedium),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        color: AppColors.primary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      _timeLeftLabel(),
                      style: theme.textTheme.labelMedium!
                          .copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final quest in quests) ...[
            QuestCard(
              quest: quest,
              onClaim: () {
                AppHaptics.success();
                AppSounds.chest();
                ref.read(sessionServiceProvider).claimQuest(quest.def);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.green,
                    content: Text(
                      '+${quest.def.rewardXp} XP  •  +${quest.def.rewardGems} 💎',
                      style: theme.textTheme.labelLarge!
                          .copyWith(color: Colors.white),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 16),
          Text('Badges', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '${progress.badges.length} of ${kBadges.length} earned',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.86,
            children: [
              for (final badge in kBadges)
                _BadgeTile(
                  badge: badge,
                  earned: progress.badges.containsKey(badge.id),
                  onTap: () => showBadgeSheet(
                    context,
                    badge: badge,
                    playerProgress: progress,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.badge,
    required this.earned,
    required this.onTap,
  });

  final BadgeDef badge;
  final bool earned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DuoCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: earned
                      ? badge.color.withValues(alpha: 0.15)
                      : AppColors.divider,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  badge.icon,
                  size: 28,
                  color: earned ? badge.color : AppColors.lockedIcon,
                ),
              ),
              if (!earned)
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: AppColors.lockedIcon,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_rounded,
                      size: 12, color: Colors.white),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium!.copyWith(
              color: earned ? AppColors.text : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

