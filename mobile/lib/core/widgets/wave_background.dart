import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

// ------------------------------------------------------------ Leaves
class LeafSpec {
  const LeafSpec(this.x, this.y, this.size, this.angle);

  final double x; // 0..1 of width
  final double y; // 0..1 of height
  final double size;
  final double angle;
}

class _LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, 0)
      ..quadraticBezierTo(w * 1.05, h * 0.38, w * 0.5, h)
      ..quadraticBezierTo(-w * 0.05, h * 0.38, w * 0.5, 0)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7BC043), Color(0xFF2E7D32)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawLine(
      Offset(w * 0.5, h * 0.08),
      Offset(w * 0.5, h * 0.92),
      Paint()
        ..color = Colors.white.withAlpha(110)
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Basil leaves that sway slowly in the background
class LeafField extends StatefulWidget {
  const LeafField({super.key, required this.leaves});

  final List<LeafSpec> leaves;

  @override
  State<LeafField> createState() => _LeafFieldState();
}

class _LeafFieldState extends State<LeafField> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * 2 * math.pi;
            return Stack(
              children: [
                for (var i = 0; i < widget.leaves.length; i++)
                  Positioned(
                    left: widget.leaves[i].x * box.maxWidth,
                    top: widget.leaves[i].y * box.maxHeight + math.sin(t + i) * 6,
                    child: Transform.rotate(
                      angle: widget.leaves[i].angle + math.sin(t + i) * 0.1,
                      child: SizedBox(
                        width: widget.leaves[i].size * 0.55,
                        height: widget.leaves[i].size,
                        child: CustomPaint(painter: _LeafPainter()),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Waves
class _WavesPainter extends CustomPainter {
  const _WavesPainter({required this.top, required this.bottom});

  final bool top;
  final bool bottom;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    Paint grad(List<Color> colors, Rect rect) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: colors,
      ).createShader(rect);

    if (top) {
      final a = Path()
        ..moveTo(w * 0.28, 0)
        ..cubicTo(w * 0.5, h * 0.075, w * 0.78, h * 0.01, w, h * 0.15)
        ..lineTo(w, 0)
        ..close();
      canvas.drawPath(a, Paint()..color = const Color(0x33FF8A3D));

      final b = Path()
        ..moveTo(w * 0.5, 0)
        ..cubicTo(w * 0.66, h * 0.065, w * 0.86, h * 0.03, w, h * 0.105)
        ..lineTo(w, 0)
        ..close();
      canvas.drawPath(b, grad(const [Color(0xFFFFA45C), Color(0xFFFF7A2F)], Rect.fromLTWH(0, 0, w, h * 0.12)));

      final c = Path()
        ..moveTo(w * 0.74, 0)
        ..cubicTo(w * 0.84, h * 0.035, w * 0.94, h * 0.03, w, h * 0.065)
        ..lineTo(w, 0)
        ..close();
      canvas.drawPath(c, grad(const [Color(0xFFFF7A2F), Color(0xFFFF5A14)], Rect.fromLTWH(0, 0, w, h * 0.08)));
    }

    if (bottom) {
      final a = Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.93)
        ..cubicTo(w * 0.3, h * 0.88, w * 0.62, h * 0.99, w, h * 0.92)
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(a, Paint()..color = const Color(0x33FF8A3D));

      final b = Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.965)
        ..cubicTo(w * 0.28, h * 0.93, w * 0.6, h, w, h * 0.95)
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(b, grad(const [Color(0xFFFFA45C), Color(0xFFFF6B2C)], Rect.fromLTWH(0, h * 0.9, w, h * 0.1)));

      final c = Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.985)
        ..cubicTo(w * 0.3, h * 0.965, w * 0.62, h, w, h * 0.975)
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(c, Paint()..color = const Color(0xFFFF5A14));
    }
  }

  @override
  bool shouldRepaint(covariant _WavesPainter oldDelegate) =>
      oldDelegate.top != top || oldDelegate.bottom != bottom;
}

// Cream gradient with flowing orange waves and optional leaves
class CreamBackground extends StatelessWidget {
  const CreamBackground({
    super.key,
    required this.child,
    this.top = true,
    this.bottom = true,
    this.leaves = const [],
  });

  final Widget child;
  final bool top;
  final bool bottom;
  final List<LeafSpec> leaves;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFAF4), Color(0xFFFFEBD9)],
            ),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _WavesPainter(top: top, bottom: bottom))),
        if (leaves.isNotEmpty) LeafField(leaves: leaves),
        child,
      ],
    );
  }
}

// ------------------------------------------------------------ Splash
class _SplashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFFF8A2B), Color(0xFFFF5A14)],
        ).createShader(Offset.zero & size),
    );

    // soft glow behind the logo
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.27),
      w * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withAlpha(70), Colors.white.withAlpha(0)],
        ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.27), radius: w * 0.62)),
    );

    // light swirls
    final swirl = Path()
      ..moveTo(0, h * 0.2)
      ..cubicBezierTo(w * 0.35, h * 0.06, w * 0.7, h * 0.34, w, h * 0.2)
      ..lineTo(w, h * 0.3)
      ..cubicBezierTo(w * 0.7, h * 0.44, w * 0.35, h * 0.16, 0, h * 0.3)
      ..close();
    canvas.drawPath(swirl, Paint()..color = Colors.white.withAlpha(24));

    final swirl2 = Path()
      ..moveTo(0, h * 0.5)
      ..cubicBezierTo(w * 0.3, h * 0.4, w * 0.65, h * 0.62, w, h * 0.46)
      ..lineTo(w, h * 0.54)
      ..cubicBezierTo(w * 0.65, h * 0.7, w * 0.3, h * 0.48, 0, h * 0.58)
      ..close();
    canvas.drawPath(swirl2, Paint()..color = Colors.white.withAlpha(18));

    // bottom waves
    final back = Path()
      ..moveTo(0, h * 0.72)
      ..cubicBezierTo(w * 0.3, h * 0.64, w * 0.65, h * 0.8, w, h * 0.68)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = const Color(0x40FFFFFF));

    final front = Path()
      ..moveTo(0, h * 0.78)
      ..cubicBezierTo(w * 0.3, h * 0.7, w * 0.7, h * 0.86, w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF7A2F), Color(0xFFE5541A)],
        ).createShader(Rect.fromLTWH(0, h * 0.7, w, h * 0.3)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _SplashPainter()),
        child,
      ],
    );
  }
}

extension on Path {
  // Short alias to keep the swirl code readable
  void cubicBezierTo(double x1, double y1, double x2, double y2, double x3, double y3) =>
      cubicTo(x1, y1, x2, y2, x3, y3);
}