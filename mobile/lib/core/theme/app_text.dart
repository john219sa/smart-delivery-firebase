import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';

class AppText {
  AppText._();

  // Playful rounded display font (used for the logotype)
  static TextStyle display(double size, {Color color = Colors.white}) =>
      GoogleFonts.lalezar(fontSize: size, color: color, height: 1.15);

  // Heavy Arabic titles
  static TextStyle title(double size, {Color color = AppColors.text, double height = 1.25}) =>
      GoogleFonts.cairo(fontSize: size, fontWeight: FontWeight.w900, color: color, height: height);

  static TextStyle body(
    double size, {
    Color color = AppColors.textMuted,
    FontWeight weight = FontWeight.w500,
  }) =>
      GoogleFonts.cairo(fontSize: size, color: color, fontWeight: weight, height: 1.6);
}
