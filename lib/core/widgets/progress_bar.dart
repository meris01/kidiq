import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rounded, animated progress bar with a subtle top highlight,
/// like Duolingo's lesson progress.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.height = 14,
    this.color = AppColors.primary,
    this.backgroundColor = AppColors.divider,
  });

  /// Progress from 0.0 to 1.0.
  final double value;
  final double height;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: backgroundColor,
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          tween: Tween(end: value.clamp(0.0, 1.0)),
          builder: (context, animated, _) {
            return Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: animated,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                  // Lighter inner stripe for a playful 3D feel.
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FractionallySizedBox(
                      heightFactor: 0.35,
                      widthFactor: 0.9,
                      child: Container(
                        margin: EdgeInsets.only(top: height * 0.18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(height),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
