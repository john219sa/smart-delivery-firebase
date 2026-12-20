import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/art/illustrations.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/widgets/app_image.dart';
import 'package:smart_delivery/core/widgets/photo_widgets.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';

class _PageData {
  const _PageData({
    required this.lead,
    required this.highlight,
    required this.subtitle,
    required this.asset,
    required this.fallback,
    this.alignment = Alignment.center,
    this.light = false, // set to true if the image has a cream / white background
  });

  final String lead;
  final String highlight;
  final String subtitle;
  final String asset;
  final Widget fallback;
  final Alignment alignment;
  final bool light;
}

const _pages = [
  _PageData(
    lead: 'اكتشف',
    highlight: 'أشهى الأكلات',
    subtitle: 'من مطاعمك المفضلة في مكان واحد',
    asset: AppAssets.pizza,
    fallback: FittedBox(child: BurgerArt(size: 300)),
    alignment: Alignment.bottomCenter,
    light: false,
  ),
  _PageData(
    lead: 'طلبك لحد',
    highlight: 'باب بيتك',
    subtitle: 'توصيل سريع وآمن في كل مكان',
    asset: AppAssets.courier,
    fallback: FittedBox(child: ScooterArt(size: 320)),
    alignment: Alignment.bottomCenter,
    light: false,
  ),
  _PageData(
    lead: 'تابع طلبك',
    highlight: 'لحظة بلحظة',
    subtitle: 'اعرف حالة طلبك من أول خطوة لحد الوصول',
    asset: AppAssets.tracking,
    fallback: FittedBox(child: MapArt(size: 300)),
    alignment: Alignment.bottomCenter,
    light: false,
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _light => _pages[_index].light;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(authControllerProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go('/login');
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = _light ? AppColors.text : Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) =>
                  _OnboardingPage(data: _pages[i], index: i, controller: _controller),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                  child: TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      backgroundColor: fg.withAlpha(28),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text('تخطي', style: AppText.body(14, color: fg, weight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 28,
              right: 28,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Row(
                    children: [
                      _ArrowButton(onTap: _next),
                      const Spacer(),
                      Row(
                        children: List.generate(
                          _pages.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _index ? 28 : 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: i == _index ? AppColors.primary : fg.withAlpha(90),
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data, required this.index, required this.controller});

  final _PageData data;
  final int index;
  final PageController controller;

  @override
  Widget build(BuildContext context) {
    final fg = data.light ? AppColors.text : Colors.white;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final page = (controller.hasClients && controller.position.haveDimensions)
            ? (controller.page ?? index.toDouble())
            : index.toDouble();
        final delta = (page - index).clamp(-1.0, 1.0).toDouble();

        return Stack(
          fit: StackFit.expand,
          children: [
            // black base so the empty area above the image blends with it
            const ColoredBox(color: Colors.black),
            // slight parallax while swiping; the full image width stays visible
            Transform.translate(
              offset: Offset(delta * -30, 0),
              child: Image.asset(
                data.asset,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.fitWidth,
                alignment: data.alignment,
                errorBuilder: (context, error, stack) => data.fallback,
              ),
            ),
            PhotoScrim(light: data.light),
            SafeArea(
              child: Opacity(
                opacity: (1 - delta.abs() * 1.4).clamp(0.0, 1.0).toDouble(),
                child: Transform.translate(
                  offset: Offset(delta * 70, 0),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 62, 24, 0),
                    child: Column(
                      children: [
                        Text(data.lead, textAlign: TextAlign.center, style: AppText.title(34, color: fg)),
                        ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (rect) => const LinearGradient(
                            colors: [Color(0xFFFFB066), Color(0xFFFF5A14)],
                          ).createShader(rect),
                          child: Text(
                            data.highlight,
                            textAlign: TextAlign.center,
                            style: AppText.title(40, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data.subtitle,
                          textAlign: TextAlign.center,
                          style: AppText.body(16, color: fg.withAlpha(215), weight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: AppGradients.button,
          ),
          border: Border.all(color: Colors.white.withAlpha(150), width: 2),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withAlpha(130), blurRadius: 24, offset: const Offset(0, 10)),
          ],
        ),
        child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 30),
      ),
    );
  }
}