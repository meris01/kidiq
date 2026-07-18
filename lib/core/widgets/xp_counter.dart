import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// XP total with a lightning bolt, animated when the value changes.
class XpCounter extends StatelessWidget {
  const XpCounter({
    super.key,
    required this.xp,
    this.size = 26,
  });

  final int xp;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$xp experience points',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, color: AppColors.amber, size: size),
          const SizedBox(width: 2),
          TweenAnimationBuilder<int>(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            tween: IntTween(begin: xp, end: xp),
            builder: (context, animated, _) {
              return Text(
                '$animated XP',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: AppColors.amberDark,
                      fontWeight: FontWeight.w800,
                      fontSize: size * 0.65,
                    ),
              );
            },
          ),
        ],
      ),
    );
  }
}
