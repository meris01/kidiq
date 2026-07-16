import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Gem (currency) counter — sky-blue diamond with total.
class GemCounter extends StatelessWidget {
  const GemCounter({super.key, required this.gems, this.size = 26});

  final int gems;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$gems gems',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.diamond_rounded, color: AppColors.skyBlue, size: size),
          const SizedBox(width: 4),
          Text(
            '$gems',
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: AppColors.skyBlueDark,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.65,
                ),
          ),
        ],
      ),
    );
  }
}
