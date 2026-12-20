import 'package:material_ui/material_ui.dart';

class AppGradients {
  AppGradients._();

  static const sunrise = [Color(0xFFFF6B2C), Color(0xFFFFB02E)];
  static const sunset = [Color(0xFFFF8A3D), Color(0xFFFF3D6E)];
  static const night = [Color(0xFF3A2218), Color(0xFFFF6B2C)];
  static const ember = [Color(0xFFE5541A), Color(0xFFFF9A3D)];

  static const button = [Color(0xFFFF6B2C), Color(0xFFFFA23D)];
  static const buttonActive = [Color(0xFFFF3D6E), Color(0xFFFF6B2C)];

  static List<Color> lerp(List<Color> a, List<Color> b, double t) => [
        Color.lerp(a[0], b[0], t)!,
        Color.lerp(a[1], b[1], t)!,
      ];
}