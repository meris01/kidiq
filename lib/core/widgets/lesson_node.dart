import 'package:flutter/material.dart';

import '../haptics.dart';
import '../sounds.dart';
import '../theme/app_theme.dart';

enum LessonNodeState { completed, current, locked }

/// Circular lesson-path node with the same solid 3D edge as [DuoButton].
///
/// - completed: green with a check
/// - current: violet, with a halo ring
/// - locked: grey with a lock, not tappable
class LessonNode extends StatefulWidget {
  const LessonNode({
    super.key,
    required this.state,
    this.icon,
    this.onTap,
    this.size = 68,
    this.label,
  });

  final LessonNodeState state;

  /// Icon shown for completed / current nodes (a check and a star by default).
  final IconData? icon;
  final VoidCallback? onTap;
  final double size;
  final String? label;

  @override
  State<LessonNode> createState() => _LessonNodeState();
}

class _LessonNodeState extends State<LessonNode> {
  static const _edge = AppSizes.buttonEdge;

  bool _pressed = false;

  bool get _tappable =>
      widget.onTap != null && widget.state != LessonNodeState.locked;

  Color get _fill => switch (widget.state) {
        LessonNodeState.completed => AppColors.green,
        LessonNodeState.current => AppColors.primary,
        LessonNodeState.locked => AppColors.locked,
      };

  Color get _edgeColor => switch (widget.state) {
        LessonNodeState.completed => AppColors.greenDark,
        LessonNodeState.current => AppColors.primaryDark,
        LessonNodeState.locked => AppColors.lockedDark,
      };

  IconData get _icon => switch (widget.state) {
        LessonNodeState.completed => widget.icon ?? Icons.check_rounded,
        LessonNodeState.current => widget.icon ?? Icons.star_rounded,
        LessonNodeState.locked => Icons.lock_rounded,
      };

  Color get _iconColor => widget.state == LessonNodeState.locked
      ? AppColors.lockedIcon
      : Colors.white;

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? _edge : 0.0;

    final node = AnimatedContainer(
      duration: const Duration(milliseconds: 70),
      width: widget.size,
      height: widget.size,
      margin: EdgeInsets.only(top: offset, bottom: _edge - offset),
      decoration: BoxDecoration(
        color: _fill,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _edgeColor,
            offset: Offset(0, _edge - offset),
            blurRadius: 0,
          ),
        ],
      ),
      child: Icon(_icon, color: _iconColor, size: widget.size * 0.45),
    );

    // The current node gets a soft halo ring around it.
    final decorated = widget.state == LessonNodeState.current
        ? Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight, width: 5),
            ),
            child: node,
          )
        : node;

    return Semantics(
      button: _tappable,
      label: widget.label ?? 'Lesson ${widget.state.name}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _tappable
            ? (_) {
                AppHaptics.light();
                AppSounds.click();
                setState(() => _pressed = true);
              }
            : null,
        onTapUp: _tappable
            ? (_) {
                setState(() => _pressed = false);
                widget.onTap!();
              }
            : null,
        onTapCancel:
            _tappable ? () => setState(() => _pressed = false) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            decorated,
            if (widget.label != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.label!,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: widget.state == LessonNodeState.locked
                          ? AppColors.textSecondary
                          : AppColors.text,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
