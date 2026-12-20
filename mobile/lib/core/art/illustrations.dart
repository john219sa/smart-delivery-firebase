import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';

Paint _gradient(
  Rect rect,
  List<Color> colors, {
  Alignment begin = Alignment.topCenter,
  Alignment end = Alignment.bottomCenter,
}) =>
    Paint()..shader = LinearGradient(begin: begin, end: end, colors: colors).createShader(rect);

// ---------------------------------------------------------------- Burger
class BurgerArt extends StatelessWidget {
  const BurgerArt({super.key, this.size = 220});

  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _BurgerPainter()));
}

class _BurgerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 200);

    // bottom bun
    final bottom = RRect.fromRectAndCorners(
      const Rect.fromLTWH(24, 152, 152, 28),
      topLeft: const Radius.circular(6),
      topRight: const Radius.circular(6),
      bottomLeft: const Radius.circular(16),
      bottomRight: const Radius.circular(16),
    );
    canvas.drawRRect(bottom, _gradient(bottom.outerRect, const [Color(0xFFF2A33A), Color(0xFFD9822B)]));

    // patty
    final patty = RRect.fromRectAndRadius(const Rect.fromLTWH(18, 126, 164, 28), const Radius.circular(14));
    canvas.drawRRect(patty, _gradient(patty.outerRect, const [Color(0xFF7A4526), Color(0xFF4A2814)]));
    final dot = Paint()..color = const Color(0x33000000);
    for (final p in const [Offset(42, 138), Offset(72, 144), Offset(104, 136), Offset(136, 144), Offset(162, 137)]) {
      canvas.drawCircle(p, 2.6, dot);
    }

    // melting cheese
    final cheese = Path()
      ..moveTo(18, 116)
      ..lineTo(182, 116)
      ..lineTo(176, 128)
      ..lineTo(156, 122)
      ..lineTo(150, 142)
      ..lineTo(138, 124)
      ..lineTo(60, 124)
      ..lineTo(52, 138)
      ..lineTo(44, 124)
      ..lineTo(24, 128)
      ..close();
    canvas.drawPath(cheese, _gradient(cheese.getBounds(), const [Color(0xFFFFD23F), Color(0xFFF7B500)]));

    // tomato
    final tomato = RRect.fromRectAndRadius(const Rect.fromLTWH(22, 106, 156, 14), const Radius.circular(7));
    canvas.drawRRect(tomato, _gradient(tomato.outerRect, const [Color(0xFFEF5350), Color(0xFFC93036)]));

    // lettuce
    final lettuce = Path()..moveTo(14, 100);
    const bumps = 9;
    const step = (186 - 14) / bumps;
    var x = 14.0;
    for (var i = 0; i < bumps; i++) {
      lettuce.quadraticBezierTo(x + step / 2, i.isEven ? 122 : 108, x + step, 100);
      x += step;
    }
    lettuce
      ..lineTo(186, 94)
      ..lineTo(14, 94)
      ..close();
    canvas.drawPath(lettuce, _gradient(lettuce.getBounds(), const [Color(0xFF9BD95A), Color(0xFF3E9B3A)]));

    // top bun
    final bun = Path()
      ..moveTo(18, 94)
      ..cubicTo(14, 12, 186, 12, 182, 94)
      ..quadraticBezierTo(100, 106, 18, 94)
      ..close();
    canvas.drawPath(bun, _gradient(bun.getBounds(), const [Color(0xFFFFC95F), Color(0xFFE58A2B)]));

    // glare
    canvas.save();
    canvas.translate(70, 52);
    canvas.rotate(-0.4);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 58, height: 12), Paint()..color = Colors.white.withAlpha(80));
    canvas.restore();

    // sesame
    final seed = Paint()..color = const Color(0xFFFBEBC8);
    for (final s in const [
      [72.0, 50.0, -0.5],
      [100.0, 42.0, 0.2],
      [130.0, 52.0, 0.6],
      [86.0, 68.0, 0.3],
      [118.0, 68.0, -0.3],
      [150.0, 72.0, 0.5],
      [54.0, 76.0, -0.4],
    ]) {
      canvas.save();
      canvas.translate(s[0], s[1]);
      canvas.rotate(s[2]);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 11, height: 5.5), seed);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --------------------------------------------------------------- Scooter
class ScooterArt extends StatelessWidget {
  const ScooterArt({super.key, this.size = 260});

  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size * 0.72, child: CustomPaint(painter: _ScooterPainter()));
}

class _ScooterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 240;
    canvas.scale(k, k);

    final dark = Paint()..color = const Color(0xFF2B2623);
    final rim = Paint()..color = const Color(0xFF9A9088);
    final stroke = Paint()
      ..color = const Color(0xFF2B2623)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void wheel(Offset c) {
      canvas.drawCircle(c, 24, dark);
      canvas.drawCircle(c, 12, rim);
      canvas.drawCircle(c, 4, dark);
    }

    wheel(const Offset(52, 132));
    wheel(const Offset(190, 132));

    // front fork
    canvas.drawLine(const Offset(172, 66), const Offset(190, 132), stroke);

    // delivery box
    final box = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 36, 66, 58), const Radius.circular(10));
    canvas.drawRRect(box, _gradient(box.outerRect, const [Color(0xFFFF7A3D), Color(0xFFE5541A)]));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(10, 36, 66, 12), const Radius.circular(10)),
      Paint()..color = Colors.white.withAlpha(60),
    );
    canvas.drawCircle(const Offset(43, 68), 14, Paint()..color = Colors.white);
    canvas.drawPath(
      Path()
        ..moveTo(37, 68)
        ..lineTo(42, 73)
        ..lineTo(50, 62),
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // body
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(64, 78, 68, 38), const Radius.circular(16));
    canvas.drawRRect(body, _gradient(body.outerRect, const [Color(0xFFFFFFFF), Color(0xFFE9E1D6)]));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(112, 104, 58, 12), const Radius.circular(6)),
      Paint()..color = const Color(0xFF3A3330),
    );

    // front shield
    final shield = Path()
      ..moveTo(148, 112)
      ..cubicTo(148, 84, 156, 58, 168, 44)
      ..lineTo(182, 50)
      ..cubicTo(176, 70, 172, 92, 170, 112)
      ..close();
    canvas.drawPath(
      shield,
      _gradient(shield.getBounds(), const [Color(0xFFFFFFFF), Color(0xFFE2D9CD)], begin: Alignment.topLeft, end: Alignment.bottomRight),
    );
    canvas.drawCircle(const Offset(180, 62), 9, Paint()..color = const Color(0x55FFD23F));
    canvas.drawCircle(const Offset(180, 62), 5, Paint()..color = const Color(0xFFFFD23F));

    // seat + handlebar
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(68, 64, 52, 15), const Radius.circular(8)),
      Paint()..color = const Color(0xFF3A2B24),
    );
    canvas.drawLine(const Offset(164, 42), const Offset(192, 36), stroke);

    // rider
    final navy = Paint()..color = const Color(0xFF2F3A5F);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(88, 22, 28, 46), const Radius.circular(13)), navy);
    final limb = Paint()
      ..color = const Color(0xFF2F3A5F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(112, 34)
        ..lineTo(140, 44)
        ..lineTo(166, 40),
      limb,
    );
    canvas.drawPath(
      Path()
        ..moveTo(98, 66)
        ..lineTo(124, 90)
        ..lineTo(138, 106),
      limb,
    );
    canvas.drawCircle(const Offset(103, 14), 10, Paint()..color = const Color(0xFFF2C9A0));
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(103, 13), radius: 13),
      math.pi,
      math.pi,
      true,
      Paint()..color = AppColors.primary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(104, 12, 14, 5), const Radius.circular(3)),
      Paint()..color = const Color(0xFF1F1B16),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ----------------------------------------------------------------- Store
class StoreArt extends StatelessWidget {
  const StoreArt({super.key, this.size = 220});

  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size * 0.9, child: CustomPaint(painter: _StorePainter()));
}

class _StorePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 220;
    canvas.scale(k, k);

    // building
    final building = RRect.fromRectAndRadius(const Rect.fromLTWH(30, 84, 160, 104), const Radius.circular(10));
    canvas.drawRRect(building, _gradient(building.outerRect, const [Color(0xFFFFF3E0), Color(0xFFF4DDBA)]));

    // windows
    for (final x in const [44.0, 140.0]) {
      final w = RRect.fromRectAndRadius(Rect.fromLTWH(x, 112, 36, 40), const Radius.circular(8));
      canvas.drawRRect(w, _gradient(w.outerRect, const [Color(0xFFBFE9F7), Color(0xFF7CC4E0)]));
      canvas.drawLine(
        Offset(x + 8, 146),
        Offset(x + 18, 118),
        Paint()
          ..color = Colors.white.withAlpha(150)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }

    // door
    final door = RRect.fromRectAndCorners(
      const Rect.fromLTWH(90, 120, 40, 68),
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
    );
    canvas.drawRRect(door, _gradient(door.outerRect, const [Color(0xFF9A5A33), Color(0xFF6B3A1F)]));
    canvas.drawCircle(const Offset(122, 158), 3, Paint()..color = const Color(0xFFFFD23F));

    // striped awning
    const stripes = 7;
    const w = 168.0 / stripes;
    for (var i = 0; i < stripes; i++) {
      final x = 26 + i * w;
      final path = Path()
        ..moveTo(x, 54)
        ..lineTo(x + w, 54)
        ..lineTo(x + w, 88)
        ..arcToPoint(Offset(x, 88), radius: const Radius.circular(w / 2), clockwise: true)
        ..close();
      canvas.drawPath(path, Paint()..color = i.isEven ? AppColors.primary : Colors.white);
    }

    // roof band + sign
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(22, 40, 176, 18), const Radius.circular(6)),
      Paint()..color = AppColors.primaryDark,
    );
    canvas.drawCircle(const Offset(110, 22), 19, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(110, 22), 13, Paint()..color = AppColors.primary);
    canvas.drawPath(
      Path()
        ..moveTo(104, 22)
        ..lineTo(109, 27)
        ..lineTo(117, 17),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ------------------------------------------------------------------- Map
class MapArt extends StatelessWidget {
  const MapArt({super.key, this.size = 250});

  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size * 0.83, child: CustomPaint(painter: _MapPainter()));
}

class _MapPainter extends CustomPainter {
  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + 10, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d += 18;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 240;
    canvas.scale(k, k);

    // card
    final card = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 10, 220, 180), const Radius.circular(26));
    canvas.drawShadow(Path()..addRRect(card), Colors.black, 10, true);
    canvas.drawRRect(card, Paint()..color = const Color(0xFFFFFBF6));
    canvas.save();
    canvas.clipRRect(card);

    // parks + roads
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(140, 108, 70, 56), const Radius.circular(14)),
      Paint()..color = const Color(0xFFD8F0D2),
    );
    final road = Paint()
      ..color = const Color(0xFFEFE4D6)
      ..strokeWidth = 9;
    for (final y in const [62.0, 104.0, 146.0]) {
      canvas.drawLine(Offset(10, y), Offset(230, y), road);
    }
    for (final x in const [64.0, 124.0, 184.0]) {
      canvas.drawLine(Offset(x, 10), Offset(x, 190), road);
    }
    canvas.restore();

    // route
    final route = Path()
      ..moveTo(40, 160)
      ..lineTo(40, 116)
      ..quadraticBezierTo(40, 104, 52, 104)
      ..lineTo(112, 104)
      ..quadraticBezierTo(124, 104, 124, 92)
      ..lineTo(124, 74)
      ..quadraticBezierTo(124, 62, 136, 62)
      ..lineTo(178, 62);
    _dashed(
      canvas,
      route,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // start point
    canvas.drawCircle(const Offset(40, 160), 10, Paint()..color = Colors.white);
    canvas.drawCircle(
      const Offset(40, 160),
      10,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // driver dot
    canvas.drawCircle(const Offset(112, 104), 13, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(112, 104), 8, Paint()..color = AppColors.primaryDark);

    // destination pin
    final pin = Path()
      ..moveTo(190, 62)
      ..cubicTo(176, 46, 170, 38, 170, 30)
      ..arcToPoint(const Offset(210, 30), radius: const Radius.circular(20), clockwise: true)
      ..cubicTo(210, 38, 204, 46, 190, 62)
      ..close();
    canvas.drawPath(pin, _gradient(pin.getBounds(), const [Color(0xFFFF8A3D), Color(0xFFE5541A)]));
    canvas.drawCircle(const Offset(190, 30), 8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}