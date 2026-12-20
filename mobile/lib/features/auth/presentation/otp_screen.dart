import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/art/illustrations.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/widgets/app_image.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/auth/domain/register_data.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.data});

  final RegisterData data;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen>
    with SingleTickerProviderStateMixin {
  static const _length = 4;
  // Demo code until the SMS/OTP backend is connected
  static const _demoCode = '1234';

  final _code = TextEditingController();
  final _focus = FocusNode();
  late final AnimationController _pulse;
  Timer? _timer;
  int _seconds = 59;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _code.addListener(() => setState(() => _error = null));
    _focus.addListener(() => setState(() {}));
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds = 59;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 0) {
        t.cancel();
        return;
      }
      setState(() => _seconds--);
    });
  }

  Future<void> _verify() async {
    if (_code.text.length < _length) {
      setState(() => _error = 'اكتب الكود كامل');
      return;
    }
    if (_code.text != _demoCode) {
      setState(() => _error = 'الكود غير صحيح، حاول تاني');
      return;
    }

    HapticFeedback.selectionClick();
    final d = widget.data;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).finishRegistration(d);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Flexible box: shrinks to fit any width, so no overflow
  Widget _box(int i) {
    final text = _code.text;
    final hasChar = i < text.length;
    final active = _focus.hasFocus && i == math.min(text.length, _length - 1);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 70,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary.withAlpha(40)
                : (hasChar
                      ? Colors.white.withAlpha(30)
                      : Colors.white.withAlpha(16)),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active
                  ? AppColors.primary
                  : (hasChar
                        ? const Color(0xFFFFB066)
                        : Colors.white.withAlpha(50)),
              width: active ? 2 : 1.2,
            ),
            boxShadow: [
              if (active)
                BoxShadow(
                  color: AppColors.primary.withAlpha(110),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
            ],
          ),
          child: Text(
            hasChar ? text[i] : '',
            style: AppText.title(28, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _pulseIcon() {
    return SizedBox(
      width: 150,
      height: 150,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final t = _pulse.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              // expanding rings
              for (final shift in [0.0, 0.5])
                Builder(
                  builder: (_) {
                    final v = (t + shift) % 1.0;
                    return Opacity(
                      opacity: (1 - v) * 0.5,
                      child: Container(
                        width: 104 + v * 46,
                        height: 104 + v * 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: AppGradients.button,
                  ),
                  border: Border.all(
                    color: Colors.white.withAlpha(150),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(140),
                      blurRadius: 34,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lunch_dining_rounded,
                  size: 54,
                  color: Colors.white,
                ),
              ),
              // small "message" badge so it still reads as a verification code
              Positioned(
                right: 22,
                bottom: 20,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(80),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.sms_rounded,
                    size: 18,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _seconds <= 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // food-themed background
            const FoodBackground(),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withAlpha(22),
                            border: Border.all(
                              color: Colors.white.withAlpha(55),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(child: _pulseIcon()),
                    const SizedBox(height: 14),
                    Text(
                      'كود التأكيد',
                      textAlign: TextAlign.center,
                      style: AppText.title(32, color: Colors.white),
                    ),
                    ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (rect) => const LinearGradient(
                        colors: [Color(0xFFFFB066), Color(0xFFFF5A14)],
                      ).createShader(rect),
                      child: Text(
                        'خطوة وتبدأ تطلب',
                        textAlign: TextAlign.center,
                        style: AppText.title(36, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'أدخل الكود المرسل إليك على',
                      textAlign: TextAlign.center,
                      style: AppText.body(
                        15,
                        color: Colors.white.withAlpha(200),
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(35),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primary.withAlpha(120),
                          ),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            widget.data.phone,
                            style: AppText.title(
                              17,
                              color: const Color(0xFFFFB066),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),

                    // glass card
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(14, 24, 14, 18),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(18),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: Colors.white.withAlpha(45),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Stack(
                                children: [
                                  GestureDetector(
                                    onTap: _focus.requestFocus,
                                    child: Row(
                                      textDirection: TextDirection.ltr,
                                      children: List.generate(_length, _box),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: Opacity(
                                      opacity: 0,
                                      child: TextField(
                                        controller: _code,
                                        focusNode: _focus,
                                        keyboardType: TextInputType.number,
                                        maxLength: _length,
                                        expands: true,
                                        maxLines: null,
                                        minLines: null,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        decoration: const InputDecoration(
                                          counterText: '',
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.error.withAlpha(40),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.error.withAlpha(120),
                                    ),
                                  ),
                                  child: Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style: AppText.body(
                                      14,
                                      color: const Color(0xFFFFB4B4),
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                              if (kDebugMode) ...[
                                const SizedBox(height: 10),
                                Text(
                                  'كود التجربة: $_demoCode',
                                  textAlign: TextAlign.center,
                                  style: AppText.body(
                                    12,
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              Center(
                                child: InkWell(
                                  onTap: canResend
                                      ? () => setState(_startTimer)
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          canResend
                                              ? 'إعادة إرسال الكود'
                                              : 'إعادة إرسال الكود (00:${_seconds.toString().padLeft(2, '0')})',
                                          style: AppText.body(
                                            14,
                                            color: canResend
                                                ? const Color(0xFFFFB066)
                                                : Colors.white70,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(
                                          Icons.refresh_rounded,
                                          size: 20,
                                          color: canResend
                                              ? const Color(0xFFFFB066)
                                              : Colors.white70,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              PrimaryButton(
                                label: 'تحقق',
                                onPressed: _verify,
                                loading: _loading,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),
                    Center(
                      child: TextButton(
                        onPressed: () => context.pop(),
                        child: Text(
                          'تغيير رقم الهاتف',
                          style: AppText.body(
                            15,
                            color: const Color(0xFFFF8A3D),
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Black background + food photo at the bottom + faint food icons.
class FoodBackground extends StatelessWidget {
  const FoodBackground({super.key});

  static const _icons = [
    (0.08, 0.09, Icons.lunch_dining_rounded, 34.0, -0.3),
    (0.88, 0.07, Icons.local_pizza_rounded, 32.0, 0.3),
    (0.91, 0.36, Icons.icecream_rounded, 34.0, 0.2),
    (0.05, 0.40, Icons.local_cafe_rounded, 32.0, -0.2),
    (0.10, 0.68, Icons.ramen_dining_rounded, 34.0, 0.3),
    (0.90, 0.66, Icons.delivery_dining_rounded, 36.0, -0.1),
    (0.50, 0.30, Icons.bakery_dining_rounded, 26.0, 0.2),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Colors.black),
            // real food photo (full width, no side cropping)
            Image.asset(
              AppAssets.tracking,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fitWidth,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stack) =>
                  const FittedBox(child: BurgerArt(size: 300)),
            ),
            // dark scrim: strong on top (text), softer at the bottom (photo shows)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF000000),
                    Color(0xF2000000),
                    Color(0xB3000000),
                    Color(0x80000000),
                  ],
                  stops: [0.0, 0.4, 0.75, 1.0],
                ),
              ),
            ),
            // orange glow behind the main icon
            Positioned(
              top: h * 0.02,
              left: w * 0.5 - 190,
              child: Container(
                width: 380,
                height: 380,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x40FF5A14), Color(0x00FF5A14)],
                  ),
                ),
              ),
            ),
            for (final i in _icons)
              Positioned(
                left: w * i.$1 - i.$4 / 2,
                top: h * i.$2,
                child: Transform.rotate(
                  angle: i.$5,
                  child: Icon(
                    i.$3,
                    size: i.$4,
                    color: const Color(0xFFFF8A3D).withAlpha(50),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
