import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Hearts (lives) counter — red heart with remaining count.
class HeartsCounter extends StatelessWidget {
  const HeartsCounter({
    super.key,
    required this.hearts,
    this.size = 26,
  });

  final int hearts;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = hearts > 0 ? AppColors.red : AppColors.lockedIcon;

    return Semantics(
      label: '$hearts hearts left',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_rounded, color: color, size: size),
          const SizedBox(width: 4),
          Text(
            '$hearts',
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.65,
                ),
          ),
        ],
      ),
    );
  }
}
