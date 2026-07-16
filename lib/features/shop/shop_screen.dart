import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptics.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/duo_card.dart';
import '../../core/widgets/gem_counter.dart';
import '../../models/shop_item.dart';
import '../../services/progress_provider.dart';

/// Shop: spend earned gems on cosmetics only.
/// NO real-money purchases in the MVP.
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  static const _categoryLabels = {
    ShopCategory.powerUp: 'Power-ups',
    ShopCategory.accessory: 'Avatar accessories',
    ShopCategory.theme: 'Path themes',
    ShopCategory.outfit: 'Mascot outfits',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(playerProgressProvider);
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          Row(
            children: [
              Text('Shop', style: theme.textTheme.headlineMedium),
              const Spacer(),
              GemCounter(gems: progress.gems, size: 30),
            ],
          ),
          const SizedBox(height: 16),
          for (final category in ShopCategory.values) ...[
            Text(_categoryLabels[category]!,
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                for (final item in kShopItems
                    .where((i) => i.category == category))
                  _ShopItemCard(item: item),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}

class _ShopItemCard extends ConsumerWidget {
  const _ShopItemCard({required this.item});

  final ShopItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(playerProgressProvider);
    final theme = Theme.of(context);
    final isFreeze = item.id == kStreakFreezeId;
    final owned = !isFreeze && progress.ownedItems.contains(item.id);
    final equipped = progress.equippedAccessory == item.id ||
        progress.equippedOutfit == item.id;
    final freezesHeld = progress.streakFreezes;
    final freezeMaxed = isFreeze && freezesHeld >= kMaxStreakFreezes;
    final affordable = progress.gems >= item.price;
    final buyable = !owned && !freezeMaxed && affordable;

    return DuoCard(
      padding: const EdgeInsets.all(12),
      onTap: buyable
          ? () => _buy(context, ref)
          : (owned && item.isWearable
              ? () => ref
                  .read(playerProgressProvider.notifier)
                  .equipItem(item)
              : null),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon,
              size: 34,
              color: owned && !equipped ? AppColors.lockedIcon : item.color),
          const SizedBox(height: 6),
          Text(
            isFreeze && freezesHeld > 0
                ? '${item.name} ($freezesHeld/$kMaxStreakFreezes)'
                : item.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          if (equipped)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'WEARING ✓',
                style: theme.textTheme.labelMedium!
                    .copyWith(color: AppColors.primary),
              ),
            )
          else if (owned || freezeMaxed)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                owned
                    ? (item.isWearable ? 'TAP TO WEAR' : 'OWNED ✓')
                    : 'MAX HELD',
                style: theme.textTheme.labelMedium!
                    .copyWith(color: AppColors.greenDark),
              ),
            )
          else
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: affordable
                    ? AppColors.skyBlue.withValues(alpha: 0.12)
                    : AppColors.divider,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.diamond_rounded,
                      size: 14,
                      color: affordable
                          ? AppColors.skyBlue
                          : AppColors.lockedIcon),
                  const SizedBox(width: 4),
                  Text(
                    '${item.price}',
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: affordable
                          ? AppColors.skyBlueDark
                          : AppColors.lockedIcon,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _buy(BuildContext context, WidgetRef ref) {
    final ok =
        ref.read(playerProgressProvider.notifier).buyItem(item);
    if (ok) {
      AppHaptics.success();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.green,
          content: Text('${item.name} unlocked! 🎉',
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      );
    }
  }
}
