import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../models/badge.dart';
import '../../../models/player_progress.dart';

/// Bottom sheet with a badge's description and progress toward earning it.
void showBadgeSheet(
  BuildContext context, {
  required BadgeDef badge,
  required PlayerProgress playerProgress,
}) {
  final earnedAtIso = playerProgress.badges[badge.id];
  final earnedAt = earnedAtIso == null ? null : DateTime.tryParse(earnedAtIso);
  final current = badge.progressOf(playerProgress).clamp(0, badge.target);
  final theme = Theme.of(context);

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: earnedAt != null
                  ? badge.color.withValues(alpha: 0.15)
                  : AppColors.divider,
              shape: BoxShape.circle,
            ),
            child: Icon(
              badge.icon,
              size: 44,
              color: earnedAt != null ? badge.color : AppColors.lockedIcon,
            ),
          ),
          const SizedBox(height: 14),
          Text(badge.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            badge.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          if (earnedAt != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Earned ${earnedAt.day}/${earnedAt.month}/${earnedAt.year} ✓',
                style: theme.textTheme.labelLarge!
                    .copyWith(color: AppColors.greenDark),
              ),
            )
          else ...[
            ProgressBar(value: current / badge.target, color: badge.color),
            const SizedBox(height: 8),
            Text(
              '$current / ${badge.target}',
              style: theme.textTheme.labelLarge!
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    ),
  );
}
