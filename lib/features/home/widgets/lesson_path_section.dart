import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/haptics.dart';
import '../../../core/sounds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bouncy.dart';
import '../../../core/widgets/lesson_node.dart';
import '../../../core/widgets/mascot.dart';
import '../../../core/widgets/pop_in.dart';
import '../../../core/widgets/pulse_ring.dart';
import '../../../models/lesson_path.dart';

/// One unit's nodes (5 lessons + boss) laid out as a winding vertical
/// path joined by dotted lines, with staggered pop-in animations.
class LessonPathSection extends StatelessWidget {
  const LessonPathSection({
    super.key,
    required this.unitSection,
    required this.onNodeTap,
  });

  final UnitSection unitSection;

  /// Called when the current node is tapped.
  final void Function(PathNode node) onNodeTap;

  static const double _spacing = 112;
  static const double _amplitude = 78;
  static const double _nodeSize = 66;
  static const double _currentNodeSize = 90;
  static const double _bossSize = 84;
  static const double _topPadding = 66;

  double _dx(int i) => _amplitude * math.sin(i * math.pi / 2);

  double _sizeFor(PathNode node) {
    if (node.status == LessonStatus.current) return _currentNodeSize;
    return node.isBoss ? _bossSize : _nodeSize;
  }

  @override
  Widget build(BuildContext context) {
    final nodes = unitSection.nodes;
    final unit = unitSection.unit;
    final height = _topPadding + nodes.length * _spacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final centers = List<Offset>.generate(
          nodes.length,
          (i) => Offset(width / 2 + _dx(i), _topPadding + i * _spacing),
        );

        final children = <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _DottedPathPainter(
                centers: centers,
                radii: [for (final n in nodes) _sizeFor(n) / 2 + 10],
                completedUpTo: nodes
                    .lastIndexWhere((n) => n.status == LessonStatus.completed),
                color: AppColors.border,
                doneColor: unit.color.withValues(alpha: 0.45),
              ),
            ),
          ),
        ];

        for (var i = 0; i < nodes.length; i++) {
          final node = nodes[i];
          final center = centers[i];
          final size = _sizeFor(node);

          if (node.status == LessonStatus.current) {
            children.addAll(_currentNodeLayers(
              context,
              node,
              center,
              size,
              unit,
              mascotOnRight: center.dx <= width / 2,
            ));
          } else {
            children.add(
              Positioned(
                left: center.dx - size / 2,
                top: center.dy - size / 2,
                child: PopIn(
                  delay: Duration(milliseconds: 60 * i),
                  playOnceId: 'node-${node.globalIndex}-${node.status.name}',
                  child: node.isBoss
                      ? BossNode(status: node.status, size: size)
                      : LessonNode(
                          state: node.status == LessonStatus.completed
                              ? LessonNodeState.completed
                              : LessonNodeState.locked,
                          size: size,
                        ),
                ),
              ),
            );
          }
        }

        return SizedBox(height: height, child: Stack(children: children));
      },
    );
  }

  /// Pulse ring + bouncing node + tooltip + mascot beside the node.
  List<Widget> _currentNodeLayers(
    BuildContext context,
    PathNode node,
    Offset center,
    double size,
    LessonUnit unit, {
    required bool mascotOnRight,
  }) {
    const ringPadding = 8.0;
    // Ring matches the node's own color (current lesson nodes are always
    // violet; bosses amber) so it reads as a glow, not a clashing halo.
    final ringColor = node.isBoss ? AppColors.amber : AppColors.primary;

    return [
      Positioned(
        left: center.dx - size / 2 - ringPadding,
        top: center.dy - size / 2 - ringPadding,
        child: IgnorePointer(
          child: PulseRing(size: size + ringPadding * 2, color: ringColor),
        ),
      ),
      Positioned(
        left: center.dx - size / 2,
        top: center.dy - size / 2,
        child: Bouncy(
          dy: 6,
          child: node.isBoss
              ? BossNode(
                  status: LessonStatus.current,
                  size: size,
                  onTap: () => onNodeTap(node),
                )
              : LessonNode(
                  state: LessonNodeState.current,
                  icon: Icons.play_arrow_rounded,
                  size: size,
                  onTap: () => onNodeTap(node),
                ),
        ),
      ),
      // Tooltip above the node
      Positioned(
        left: center.dx - 46,
        top: center.dy - size / 2 - 44,
        child: IgnorePointer(
          child: Bouncy(
            dy: 4,
            duration: const Duration(milliseconds: 1100),
            child: Container(
              width: 92,
              padding: const EdgeInsets.symmetric(vertical: 7),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: node.isBoss ? AppColors.amber : AppColors.border,
                  width: 2,
                ),
              ),
              child: Text(
                node.isBoss ? 'BOSS!' : 'START',
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: node.isBoss ? AppColors.amberDark : unit.color,
                      letterSpacing: 1.5,
                    ),
              ),
            ),
          ),
        ),
      ),
      // Mascot cheering next to the current node
      Positioned(
        left: mascotOnRight
            ? center.dx + size / 2 + 10
            : center.dx - size / 2 - 102,
        top: center.dy - 46,
        child: const IgnorePointer(
          child: Bouncy(dy: 5, child: Mascot(size: 92)),
        ),
      ),
    ];
  }
}

/// Gold rotated-square boss node with the same solid 3D edge.
class BossNode extends StatefulWidget {
  const BossNode({
    super.key,
    required this.status,
    required this.size,
    this.onTap,
  });

  final LessonStatus status;
  final double size;
  final VoidCallback? onTap;

  @override
  State<BossNode> createState() => _BossNodeState();
}

class _BossNodeState extends State<BossNode> {
  static const _edge = AppSizes.buttonEdge;

  bool _pressed = false;

  bool get _tappable =>
      widget.onTap != null && widget.status == LessonStatus.current;

  Color get _fill => switch (widget.status) {
        LessonStatus.completed => AppColors.green,
        LessonStatus.current => AppColors.amber,
        LessonStatus.locked => AppColors.locked,
      };

  Color get _edgeColor => switch (widget.status) {
        LessonStatus.completed => AppColors.greenDark,
        LessonStatus.current => AppColors.amberDark,
        LessonStatus.locked => AppColors.lockedDark,
      };

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? _edge : 0.0;

    return GestureDetector(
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
      onTapCancel: _tappable ? () => setState(() => _pressed = false) : null,
      child: Transform.rotate(
        angle: 3 * math.pi / 180,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          width: widget.size,
          height: widget.size,
          margin: EdgeInsets.only(top: offset, bottom: _edge - offset),
          decoration: BoxDecoration(
            color: _fill,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _edgeColor,
                offset: Offset(0, _edge - offset),
                blurRadius: 0,
              ),
            ],
          ),
          child: Icon(
            widget.status == LessonStatus.completed
                ? Icons.check_rounded
                : Icons.military_tech_rounded,
            color: widget.status == LessonStatus.locked
                ? AppColors.lockedIcon
                : Colors.white,
            size: widget.size * 0.5,
          ),
        ),
      ),
    );
  }
}

/// Dotted connector lines; segments behind completed nodes take the
/// unit color for a satisfying "trail of progress".
class _DottedPathPainter extends CustomPainter {
  _DottedPathPainter({
    required this.centers,
    required this.radii,
    required this.completedUpTo,
    required this.color,
    required this.doneColor,
  });

  final List<Offset> centers;
  final List<double> radii;
  final int completedUpTo;
  final Color color;
  final Color doneColor;

  @override
  void paint(Canvas canvas, Size size) {
    const dotRadius = 4.0;
    const dotSpacing = 18.0;

    for (var i = 0; i < centers.length - 1; i++) {
      final paint = Paint()
        ..color = i < completedUpTo ? doneColor : color;
      final a = centers[i];
      final b = centers[i + 1];
      final delta = b - a;
      final distance = delta.distance;
      final dir = delta / distance;

      final start = a + dir * radii[i];
      final end = b - dir * radii[i + 1];
      final usable = (end - start).distance;
      if (usable <= 0) continue;

      final count = (usable / dotSpacing).floor();
      for (var d = 0; d <= count; d++) {
        final t = count == 0 ? 0.5 : d / count;
        canvas.drawCircle(start + dir * (usable * t), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DottedPathPainter oldDelegate) =>
      oldDelegate.centers != centers ||
      oldDelegate.completedUpTo != completedUpTo;
}
