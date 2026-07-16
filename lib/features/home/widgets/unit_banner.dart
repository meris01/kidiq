import 'package:flutter/material.dart';

import '../../../core/widgets/duo_button.dart';
import '../../../models/lesson_path.dart';

/// Colored banner card introducing a unit section on the path.
class UnitBanner extends StatelessWidget {
  const UnitBanner({
    super.key,
    required this.unitSection,
    this.onStart,
  });

  final UnitSection unitSection;

  /// Shown as a white START button when this unit holds the current node.
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final unit = unitSection.unit;
    final theme = Theme.of(context);
    final showStart = unitSection.hasCurrent && onStart != null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: unit.color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: unit.edgeColor, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UNIT ${unitSection.unitIndex + 1}',
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unit.name,
                  style: theme.textTheme.headlineSmall!
                      .copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  unit.description,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          if (showStart) ...[
            const SizedBox(width: 12),
            SizedBox(
              width: 108,
              child: DuoButton(
                label: 'Start',
                color: Colors.white,
                textColor: unit.color,
                height: 44,
                onPressed: onStart,
              ),
            ),
          ] else ...[
            const SizedBox(width: 12),
            Icon(
              unit.icon,
              color: Colors.white.withValues(alpha: 0.5),
              size: 44,
            ),
          ],
        ],
      ),
    );
  }
}
