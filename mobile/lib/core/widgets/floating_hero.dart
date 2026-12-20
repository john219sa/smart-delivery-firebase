import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

// Makes its child float up and down with a soft shadow underneath
class FloatingHero extends StatefulWidget {
  const FloatingHero({super.key, required this.child, this.amplitude = 14, this.tilt = 0.04});

  final Widget child;
  final double amplitude;
  final double tilt;

  @override
  State<FloatingHero> createState() => _FloatingHeroState();
}

class _FloatingHeroState extends State<FloatingHero> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final s = math.sin(_c.value * 2 * math.pi);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, s * widget.amplitude),
              child: Transform.rotate(angle: s * widget.tilt, child: child),
            ),
            const SizedBox(height: 14),
            Container(
              width: 120 - s * 16,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(45),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ],
        );
      },
    );
  }
}