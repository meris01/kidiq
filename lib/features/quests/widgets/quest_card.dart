import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duo_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../services/progress_provider.dart';

/// One daily quest: icon, title, animated progress bar, and a chest at
/// the end that shakes when it's ready to open.
class QuestCard extends StatefulWidget {
  const QuestCard({super.key, required this.quest, required this.onClaim});

  final QuestState quest;
  final VoidCallback onClaim;

  @override
  State<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<QuestCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.quest.claimable) _shake.repeat();
  }

  @override
  void didUpdateWidget(QuestCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quest.claimable && !_shake.isAnimating) {
      _shake.repeat();
    } else if (!widget.quest.claimable && _shake.isAnimating) {
      _shake.stop();
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    final def = quest.def;
    final theme = Theme.of(context);

    return DuoCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: def.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(def.icon, color: def.color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(def.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ProgressBar(
                        value: quest.progress / def.target,
                        color: def.color,
                        height: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${quest.progress}/${def.target}',
                      style: theme.textTheme.labelMedium!
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _ChestButton(
            quest: quest,
            shake: _shake,
            onClaim: widget.onClaim,
          ),
        ],
      ),
    );
  }
}

class _ChestButton extends StatelessWidget {
  const _ChestButton({
    required this.quest,
    required this.shake,
    required this.onClaim,
  });

  final QuestState quest;
  final AnimationController shake;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    if (quest.claimed) {
      return const SizedBox(
        width: 44,
        child: Icon(Icons.check_circle_rounded,
            color: AppColors.green, size: 32),
      );
    }

    final chest = Icon(
      Icons.card_giftcard_rounded,
      size: 32,
      color: quest.claimable ? AppColors.amberDark : AppColors.lockedIcon,
    );

    if (!quest.claimable) return SizedBox(width: 44, child: chest);

    // Ready: scale in and shake until tapped.
    return GestureDetector(
      onTap: onClaim,
      child: SizedBox(
        width: 44,
        child: AnimatedBuilder(
          animation: shake,
          builder: (context, child) {
            final t = shake.value;
            // Short shake burst at the start of each cycle.
            final angle = t < 0.3
                ? math.sin(t * math.pi * 10) * 0.18
                : 0.0;
            final scale = 1.0 + (t < 0.3 ? 0.1 : 0.0);
            return Transform.rotate(
              angle: angle,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: chest,
        ),
      ),
    );
  }
}
