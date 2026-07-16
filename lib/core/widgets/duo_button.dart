import 'package:flutter/material.dart';

import '../haptics.dart';
import '../sounds.dart';
import '../theme/app_theme.dart';

/// Duolingo-style 3D button: solid fill, fully rounded, with a darker
/// solid bottom edge (no blur) that the button presses down into on tap.
class DuoButton extends StatefulWidget {
  const DuoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color = AppColors.primary,
    this.edgeColor,
    this.textColor = Colors.white,
    this.icon,
    this.height = AppSizes.buttonHeight,
    this.uppercase = true,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Main fill color. The bottom edge defaults to a darker shade of this.
  final Color color;

  /// Override for the solid bottom-edge color.
  final Color? edgeColor;
  final Color textColor;
  final IconData? icon;
  final double height;
  final bool uppercase;

  @override
  State<DuoButton> createState() => _DuoButtonState();
}

class _DuoButtonState extends State<DuoButton> {
  static const _edge = AppSizes.buttonEdge;
  static const _pressDuration = Duration(milliseconds: 70);

  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  Color get _fill => _enabled ? widget.color : AppColors.locked;

  Color get _edgeColor {
    if (!_enabled) return AppColors.lockedDark;
    if (widget.edgeColor != null) return widget.edgeColor!;
    final hsl = HSLColor.fromColor(widget.color);
    return hsl.withLightness((hsl.lightness - 0.14).clamp(0.0, 1.0)).toColor();
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? _edge : 0.0;
    final label =
        widget.uppercase ? widget.label.toUpperCase() : widget.label;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled
            ? (_) {
                AppHaptics.light();
                AppSounds.click();
                _setPressed(true);
              }
            : null,
        onTapUp: _enabled
            ? (_) {
                _setPressed(false);
                widget.onPressed!();
              }
            : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        child: AnimatedContainer(
          duration: _pressDuration,
          height: widget.height,
          margin: EdgeInsets.only(top: offset, bottom: _edge - offset),
          decoration: BoxDecoration(
            color: _fill,
            borderRadius: BorderRadius.circular(widget.height / 2),
            boxShadow: [
              BoxShadow(
                color: _edgeColor,
                offset: Offset(0, _edge - offset),
                blurRadius: 0, // solid edge, never blurred
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: widget.textColor, size: 22),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color:
                          _enabled ? widget.textColor : AppColors.lockedIcon,
                      fontSize: 16,
                      letterSpacing: 0.8,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
