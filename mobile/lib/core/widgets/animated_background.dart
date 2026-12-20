import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

// Moving gradient with soft glowing blobs
class AnimatedMeshBackground extends StatefulWidget {
  const AnimatedMeshBackground({super.key, required this.colors, this.child});

  final List<Color> colors;
  final Widget? child;

  @override
  State<AnimatedMeshBackground> createState() => _AnimatedMeshBackgroundState();
}

class _AnimatedMeshBackgroundState extends State<AnimatedMeshBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 28))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _blob(Alignment alignment, double size, Color color) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value * 2 * math.pi;
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.colors,
                ),
              ),
            ),
            _blob(Alignment(math.sin(t) * 0.8, math.cos(t) * 0.6 - 0.3), 300, Colors.white.withAlpha(60)),
            _blob(Alignment(math.cos(t) * 0.9, math.sin(t) * 0.7 + 0.5), 360, widget.colors.last.withAlpha(150)),
            _blob(Alignment(math.sin(t + 2) * 0.9, math.cos(t + 1) * 0.8), 260, const Color(0x55FFD27A)),
            if (widget.child != null) widget.child!,
          ],
        );
      },
    );
  }
}

class _Particle {
  const _Particle(this.x, this.y, this.size, this.speed, this.phase, this.shape, this.alpha);

  final double x;
  final double y;
  final double size;
  final int speed;
  final double phase;
  final int shape;
  final int alpha;
}

// Small floating shapes (bubbles, rounded squares, sesame seeds)
class FloatingDecor extends StatefulWidget {
  const FloatingDecor({super.key, this.count = 14});

  final int count;

  @override
  State<FloatingDecor> createState() => _FloatingDecorState();
}

class _FloatingDecorState extends State<FloatingDecor> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();
  late final List<_Particle> _particles = _generate();

  List<_Particle> _generate() {
    final r = math.Random(11);
    return List.generate(
      widget.count,
      (i) => _Particle(
        r.nextDouble(),
        r.nextDouble(),
        8 + r.nextDouble() * 22,
        1 + r.nextInt(2),
        r.nextDouble() * math.pi * 2,
        r.nextInt(3),
        40 + r.nextInt(70),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _shape(_Particle p, double t) {
    final color = Colors.white.withAlpha(p.alpha);
    final angle = math.sin(t * p.speed + p.phase) * 0.2;
    switch (p.shape) {
      case 0:
        return Container(
          width: p.size,
          height: p.size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );
      case 1:
        return Transform.rotate(
          angle: angle,
          child: Container(
            width: p.size,
            height: p.size,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(p.size * 0.3)),
          ),
        );
      default:
        return Transform.rotate(
          angle: angle + 0.8,
          child: Container(
            width: p.size * 0.45,
            height: p.size,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(p.size)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * math.pi * 2;
            return Stack(
              children: [
                for (final p in _particles)
                  Positioned(
                    left: p.x * box.maxWidth,
                    top: p.y * box.maxHeight + math.sin(t * p.speed + p.phase) * 6,
                    child: _shape(p, t),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Curved bottom edge for hero areas
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path()..lineTo(0, size.height - 40);
    p.quadraticBezierTo(size.width * 0.25, size.height, size.width * 0.5, size.height - 28);
    p.quadraticBezierTo(size.width * 0.78, size.height - 58, size.width, size.height - 18);
    p
      ..lineTo(size.width, 0)
      ..close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}