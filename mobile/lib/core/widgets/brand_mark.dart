import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/widgets/app_logo.dart';

// Logo pin + "وصلت" logotype + WASLAT
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.light = false, this.scale = 1});

  final bool light;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final main = light ? Colors.white : AppColors.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(
          size: 96 * scale,
          color: main,
          checkColor: light ? AppColors.primaryDark : Colors.white,
        ),
        SizedBox(height: 4 * scale),
        Text('وصلت', style: AppText.display(66 * scale, color: main)),
        Text(
          'WASLAT',
          style: GoogleFonts.montserrat(
            fontSize: 16 * scale,
            fontWeight: FontWeight.w800,
            letterSpacing: 7,
            color: light ? Colors.white : AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}