import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Streak counter with a flame icon. Grey when the streak is inactive.
class StreakFlame extends StatelessWidget {
  const StreakFlame({
    super.key,
    required this.streak,
    this.active = true,
    this.size = 26,
  });

  final int streak;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.amber : AppColors.lockedIcon;

    return Semantics(
      label: '$streak day streak',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, color: color, size: size),
          const SizedBox(width: 4),
          Text(
            '$streak',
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
