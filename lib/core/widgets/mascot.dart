import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/shop_item.dart';
import '../../services/progress_provider.dart';
import '../theme/app_theme.dart';

/// The KidIQ owl mascot, wearing whatever cosmetics are equipped
/// (accessory on the head, outfit badge by the feet). Falls back to an
/// owl emoji if the asset ever fails to load.
class Mascot extends ConsumerWidget {
  const Mascot({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessory = shopItemById(ref.watch(
        playerProgressProvider.select((p) => p.equippedAccessory)));
    final outfit = shopItemById(ref.watch(
        playerProgressProvider.select((p) => p.equippedOutfit)));

    final owl = Image.asset(
      'assets/images/mascot.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.primaryLight,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text('🦉', style: TextStyle(fontSize: size * 0.5)),
      ),
    );

    if (accessory?.wearEmoji == null && outfit?.wearEmoji == null) {
      return owl;
    }

    // Anchors measured on the 512px mascot image:
    // glasses/eyes span x 41-76%, y 30-44%; head top rests at y ~21%.
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          owl,
          if (accessory?.wearEmoji != null)
            if (accessory!.wearSlot == WearSlot.eyes)
              // Shades sit right over the owl's own glasses.
              Positioned(
                left: size * 0.40,
                top: size * 0.19,
                child: Text(
                  accessory.wearEmoji!,
                  style: TextStyle(fontSize: size * 0.33, height: 1),
                ),
              )
            else
              // Hat / crown rests on top of the head, slightly tilted.
              Positioned(
                left: size * 0.36,
                top: -size * 0.05,
                child: Transform.rotate(
                  angle: -0.12,
                  child: Text(
                    accessory.wearEmoji!,
                    style: TextStyle(fontSize: size * 0.30, height: 1),
                  ),
                ),
              ),
          // Outfit badge tucked by the feet.
          if (outfit?.wearEmoji != null)
            Positioned(
              bottom: size * 0.02,
              right: size * 0.02,
              child: Text(
                outfit!.wearEmoji!,
                style: TextStyle(fontSize: size * 0.24, height: 1),
              ),
            ),
        ],
      ),
    );
  }
}
