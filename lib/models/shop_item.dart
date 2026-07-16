import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

enum ShopCategory { accessory, theme, outfit, powerUp }

/// Where a wearable sits on the mascot.
enum WearSlot { head, eyes }

/// Cosmetic (gem-only) shop item. NO real-money purchases in the MVP.
class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.price,
    required this.category,
    this.wearEmoji,
    this.wearSlot,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int price;
  final ShopCategory category;

  /// Emoji drawn on the mascot when this item is equipped.
  final String? wearEmoji;

  /// Placement on the mascot (accessories only).
  final WearSlot? wearSlot;

  bool get isWearable =>
      category == ShopCategory.accessory || category == ShopCategory.outfit;
}

ShopItem? shopItemById(String? id) {
  if (id == null) return null;
  for (final item in kShopItems) {
    if (item.id == id) return item;
  }
  return null;
}

/// Special item id: protects the streak for one missed day.
const kStreakFreezeId = 'streak-freeze';
const kStreakFreezePrice = 200;
const kMaxStreakFreezes = 2;

final kShopItems = <ShopItem>[
  const ShopItem(
    id: kStreakFreezeId,
    name: 'Streak Freeze',
    icon: Icons.ac_unit_rounded,
    color: AppColors.skyBlue,
    price: kStreakFreezePrice,
    category: ShopCategory.powerUp,
  ),
  const ShopItem(
    id: 'hat-wizard',
    name: 'Magic Hat',
    icon: Icons.auto_fix_high_rounded,
    color: AppColors.primary,
    price: 80,
    category: ShopCategory.accessory,
    wearEmoji: '🎩',
    wearSlot: WearSlot.head,
  ),
  const ShopItem(
    id: 'glasses-cool',
    name: 'Cool Shades',
    icon: Icons.visibility_rounded,
    color: AppColors.text,
    price: 60,
    category: ShopCategory.accessory,
    wearEmoji: '🕶️',
    wearSlot: WearSlot.eyes,
  ),
  const ShopItem(
    id: 'crown-gold',
    name: 'Golden Crown',
    icon: Icons.workspace_premium_rounded,
    color: AppColors.amber,
    price: 150,
    category: ShopCategory.accessory,
    wearEmoji: '👑',
    wearSlot: WearSlot.head,
  ),
  const ShopItem(
    id: 'theme-space',
    name: 'Space Path',
    icon: Icons.rocket_launch_rounded,
    color: AppColors.primary,
    price: 120,
    category: ShopCategory.theme,
  ),
  const ShopItem(
    id: 'theme-ocean',
    name: 'Ocean Path',
    icon: Icons.water_rounded,
    color: AppColors.skyBlue,
    price: 120,
    category: ShopCategory.theme,
  ),
  const ShopItem(
    id: 'theme-jungle',
    name: 'Jungle Path',
    icon: Icons.forest_rounded,
    color: AppColors.green,
    price: 120,
    category: ShopCategory.theme,
  ),
  const ShopItem(
    id: 'outfit-astro',
    name: 'Astronaut Suit',
    icon: Icons.rocket_rounded,
    color: AppColors.skyBlue,
    price: 100,
    category: ShopCategory.outfit,
    wearEmoji: '🚀',
  ),
  const ShopItem(
    id: 'outfit-super',
    name: 'Super Cape',
    icon: Icons.flash_on_rounded,
    color: AppColors.red,
    price: 100,
    category: ShopCategory.outfit,
    wearEmoji: '🦸',
  ),
];
