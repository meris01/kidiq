import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/haptics.dart';
import '../../../core/sounds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bouncy.dart';
import '../../../models/daily_stats.dart';
import '../../../services/progress_provider.dart';

/// One free chest per day, just for showing up — the login reward.
class DailyChestCard extends ConsumerWidget {
  const DailyChestCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastClaim = ref.watch(
        playerProgressProvider.select((p) => p.lastDailyChestDate));
    final claimedToday = lastClaim == DailyStats.keyFor(DateTime.now());
    final theme = Theme.of(context);

    if (claimedToday) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        final gems =
            ref.read(playerProgressProvider.notifier).claimDailyChest();
        if (gems == null) return;
        AppSounds.chest();
        AppHaptics.success();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.green,
            content: Text(
              'Daily chest opened: +$gems 💎',
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.amber.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.amber, width: 2),
        ),
        child: Row(
          children: [
            const Bouncy(
              dy: 4,
              child: Text('🎁', style: TextStyle(fontSize: 36)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Daily chest!', style: theme.textTheme.titleLarge),
                  Text(
                    'Tap to open your free gift 💎',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.amberDark, size: 30),
          ],
        ),
      ),
    );
  }
}
