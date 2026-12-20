import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';

class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  bool _active = false;

  void _setActive(bool value) {
    if (_active != value) setState(() => _active = value);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _setActive(true),
      onExit: (_) => _setActive(false),
      child: GestureDetector(
        onTapDown: (_) => _setActive(true),
        onTapUp: (_) => _setActive(false),
        onTapCancel: () => _setActive(false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onPressed();
        },
        child: AnimatedScale(
          scale: _active ? 0.98 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _active ? AppColors.primary : AppColors.border, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(_active ? 30 : 14),
                  blurRadius: _active ? 18 : 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 24, height: 24, child: CustomPaint(painter: _GoogleLogoPainter())),
                const SizedBox(width: 12),
                Text(
                  widget.label,
                  style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The Google "G" drawn with four colored arcs
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  double _rad(double deg) => deg * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    final stroke = s * 0.22;
    final r = s / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: c, radius: r);

    Paint ring(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawArc(rect, _rad(200), _rad(115), false, ring(const Color(0xFFEA4335)));
    canvas.drawArc(rect, _rad(140), _rad(60), false, ring(const Color(0xFFFBBC05)));
    canvas.drawArc(rect, _rad(40), _rad(100), false, ring(const Color(0xFF34A853)));
    canvas.drawArc(rect, _rad(350), _rad(50), false, ring(const Color(0xFF4285F4)));
    canvas.drawRect(
      Rect.fromLTWH(c.dx, c.dy - stroke / 2, r + stroke / 2, stroke),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: const CustomPaint(painter: _GoogleLogoPainter()));
}