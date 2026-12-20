import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';

// Gradient button with a moving shine. Pressing it (or hovering with a mouse)
// flips the gradient to a hot pink-orange and lifts the glow.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> with SingleTickerProviderStateMixin {
  late final AnimationController _shine =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..repeat();
  bool _active = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  void _setActive(bool value) {
    if (_active != value) setState(() => _active = value);
  }

  @override
  Widget build(BuildContext context) {
    final on = _active && _enabled;
    final colors = on ? AppGradients.buttonActive : AppGradients.button;

    return MouseRegion(
      cursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => _setActive(true),
      onExit: (_) => _setActive(false),
      child: GestureDetector(
        onTapDown: (_) {
          if (_enabled) _setActive(true);
        },
        onTapUp: (_) => _setActive(false),
        onTapCancel: () => _setActive(false),
        onTap: () {
          if (!_enabled) return;
          HapticFeedback.selectionClick();
          widget.onPressed!();
        },
        child: AnimatedScale(
          scale: on ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
            height: 58,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
              borderRadius: BorderRadius.circular(29),
              boxShadow: [
                BoxShadow(
                  color: colors.first.withAlpha(on ? 150 : 95),
                  blurRadius: on ? 28 : 18,
                  offset: Offset(0, on ? 12 : 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(29),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _shine,
                    builder: (context, _) => Align(
                      alignment: Alignment(-1.6 + 3.2 * _shine.value, 0),
                      child: Transform.rotate(
                        angle: 0.35,
                        child: Container(width: 46, height: 140, color: Colors.white.withAlpha(48)),
                      ),
                    ),
                  ),
                  if (widget.loading)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label,
                          style: GoogleFonts.cairo(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        if (widget.icon != null) ...[
                          const SizedBox(width: 8),
                          AnimatedSlide(
                            offset: Offset(on ? -0.3 : 0, 0),
                            duration: const Duration(milliseconds: 200),
                            child: Icon(widget.icon, color: Colors.white, size: 22),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}