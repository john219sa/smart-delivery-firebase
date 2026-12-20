import 'package:material_ui/material_ui.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';

// Image that fills the whole screen, with a very slow subtle zoom
class FullBleedImage extends StatelessWidget {
  const FullBleedImage({
    super.key,
    required this.asset,
    required this.fallback,
    this.alignment = Alignment.center,
  });

  final String asset;
  final Widget fallback;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ClipRect(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1.0, end: 1.06),
          duration: const Duration(seconds: 14),
          curve: Curves.easeOut,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, alignment: alignment, child: child),
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: alignment,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A0F0A), Color(0xFF5A2410)],
                ),
              ),
              child: Center(child: fallback),
            ),
          ),
        ),
      ),
    );
  }
}

// Soft gradients above and below a photo so text and buttons stay readable
class PhotoScrim extends StatelessWidget {
  const PhotoScrim({super.key, this.light = false});

  // Use light = true for images that have a cream / white background
  final bool light;

  @override
  Widget build(BuildContext context) {
    final base = light ? const Color(0xFFFFF7EE) : const Color(0xFF0E0907);

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.34, 0.58, 1],
                colors: [
                  base.withAlpha(235),
                  base.withAlpha(0),
                  base.withAlpha(0),
                  base.withAlpha(245),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, 1.15),
                radius: 0.95,
                colors: [
                  const Color(0xFFFF6B2C).withAlpha(light ? 45 : 85),
                  const Color(0xFFFF6B2C).withAlpha(0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Round frame with a gradient ring and a soft glow
class ImageFrame extends StatelessWidget {
  const ImageFrame({
    super.key,
    required this.asset,
    required this.fallback,
    this.size = 170,
  });

  final String asset;
  final Widget fallback;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 28,
      height: size + 28,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size + 28,
            height: size + 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withAlpha(55), width: 1.4),
            ),
          ),
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: [
                  Color(0xFFFF6B2C),
                  Color(0xFFFFC15F),
                  Color(0xFFFF3D6E),
                  Color(0xFFFF6B2C),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withAlpha(110),
                  blurRadius: 36,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: Container(
                color: const Color(0xFF0E0907),
                width: double.infinity,
                height: double.infinity,
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Center(child: fallback),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}