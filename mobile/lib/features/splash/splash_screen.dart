import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_delivery/core/art/illustrations.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/widgets/app_image.dart';
import 'package:smart_delivery/core/widgets/brand_mark.dart';
import 'package:smart_delivery/core/widgets/photo_widgets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // black base so the empty area above the image blends with it
            const ColoredBox(color: Colors.black),
            // full image width stays visible (no side cropping)
            Image.asset(
              AppAssets.splashMeal,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fitWidth,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stack) =>
                  const FittedBox(child: BurgerArt(size: 300)),
            ),
            const PhotoScrim(),
            SafeArea(
              child: Column(
                children: [
                  SizedBox(height: size.height * 0.06),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.85, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, child) => Opacity(
                      opacity: ((v - 0.85) / 0.15).clamp(0.0, 1.0).toDouble(),
                      child: Transform.scale(scale: v, child: child),
                    ),
                    child: const BrandMark(light: true),
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOut,
                    builder: (context, v, child) => Opacity(opacity: v, child: child),
                    child: Text(
                      'أكلك .. وصل',
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFFE9D6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 44,
              child: Center(
                child: SizedBox(
                  width: 120,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Stack(
                      children: [
                        Container(color: Colors.white.withAlpha(50)),
                        Positioned.fill(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 1800),
                            curve: Curves.easeInOut,
                            builder: (context, v, _) => FractionallySizedBox(
                              widthFactor: v,
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(colors: AppGradients.button),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}