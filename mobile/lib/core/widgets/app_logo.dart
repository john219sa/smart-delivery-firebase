import 'package:material_ui/material_ui.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';

// Location pin with a check mark inside (the Waslet logo idea)
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 96,
    this.color = Colors.white,
    this.checkColor = AppColors.primary,
  });

  final double size;
  final Color color;
  final Color checkColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.location_on_rounded, size: size, color: color),
          Padding(
            padding: EdgeInsets.only(bottom: size * 0.12),
            child: Icon(Icons.check_rounded, size: size * 0.38, color: checkColor),
          ),
        ],
      ),
    );
  }
}