import 'package:material_ui/material_ui.dart';

class AppAssets {
  AppAssets._();

  static const splashMeal = 'assets/images/splash_meal.png';
  static const pizza = 'assets/images/onboarding_pizza.png';
  static const courier = 'assets/images/onboarding_courier.png';
  static const tracking = 'assets/images/onboarding_tracking.png';
  static const envelope = 'assets/images/otp_envelope.png';
}

// Shows the real image, or a drawn fallback if the file is not added yet
class AppImage extends StatelessWidget {
  const AppImage({super.key, required this.asset, required this.fallback, this.height});

  final String asset;
  final Widget fallback;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}