import 'package:flutter/material.dart';

/// Gently bounces its child up and down forever — used for the mascot
/// and the current lesson node.
class Bouncy extends StatefulWidget {
  const Bouncy({
    super.key,
    required this.child,
    this.dy = 8,
    this.duration = const Duration(milliseconds: 900),
  });

  final Widget child;
  final double dy;
  final Duration duration;

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  late final Animation<double> _offset = Tween<double>(begin: 0, end: -widget.dy)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      builder: (context, child) =>
          Transform.translate(offset: Offset(0, _offset.value), child: child),
      child: widget.child,
    );
  }
}
