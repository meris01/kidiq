import 'package:flutter/material.dart';

/// Scales+fades its child in after [delay] — used to stagger path nodes
/// and cards so the home screen feels alive.
///
/// Pass a [playOnceId] for widgets inside scrollables: the animation then
/// runs only the first time that id appears in this app session, instead
/// of replaying every time the widget scrolls back into view.
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
    this.playOnceId,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final String? playOnceId;

  static final _played = <String>{};

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _scale =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);

  bool get _alreadyPlayed =>
      widget.playOnceId != null &&
      PopIn._played.contains(widget.playOnceId);

  @override
  void initState() {
    super.initState();
    if (_alreadyPlayed) {
      _controller.value = 1;
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (!mounted) return;
      _controller.forward();
      final id = widget.playOnceId;
      if (id != null) PopIn._played.add(id);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _controller.value.clamp(0.0, 1.0),
        child: Transform.scale(scale: _scale.value, child: child),
      ),
      child: widget.child,
    );
  }
}
