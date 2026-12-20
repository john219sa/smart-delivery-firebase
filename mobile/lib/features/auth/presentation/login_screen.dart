import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/art/illustrations.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/validators.dart';
import 'package:smart_delivery/core/widgets/app_image.dart';
import 'package:smart_delivery/core/widgets/brand_mark.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.selectionClick();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).login(
            email: _email.text.trim(),
            password: _password.text,
          );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _soon(String what) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what هيتفعل قريباً')));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // black base
            const ColoredBox(color: Colors.black),
            // food photo at the bottom (full width, no side cropping)
            Image.asset(
              AppAssets.pizza,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fitWidth,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stack) =>
                  const FittedBox(child: BurgerArt(size: 300)),
            ),
            // dark gradient so the form stays readable over the photo
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF000000),
                    Color(0xF2000000),
                    Color(0xB3000000),
                    Color(0x66000000),
                  ],
                  stops: [0.0, 0.35, 0.7, 1.0],
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: BrandMark(light: true, scale: 0.8)),
                      const SizedBox(height: 18),
                      Text(
                        'مرحباً بك',
                        textAlign: TextAlign.center,
                        style: AppText.title(32, color: Colors.white),
                      ),
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (rect) => const LinearGradient(
                          colors: [Color(0xFFFFB066), Color(0xFFFF5A14)],
                        ).createShader(rect),
                        child: Text(
                          'مجدداً 👋',
                          textAlign: TextAlign.center,
                          style: AppText.title(36, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'سجّل دخولك واطلب أكلك المفضل',
                        textAlign: TextAlign.center,
                        style: AppText.body(15, color: Colors.white.withAlpha(200), weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 26),

                      // glass card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.white.withAlpha(45)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _DarkField(
                                  controller: _email,
                                  label: 'البريد الإلكتروني',
                                  icon: Icons.mail_outline_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: Validators.email,
                                ),
                                const SizedBox(height: 14),
                                _DarkField(
                                  controller: _password,
                                  label: 'كلمة المرور',
                                  icon: Icons.lock_outline_rounded,
                                  obscure: _obscure,
                                  textInputAction: TextInputAction.done,
                                  validator: Validators.required,
                                  suffix: IconButton(
                                    icon: Icon(
                                      _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      color: Colors.white70,
                                    ),
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () => setState(() => _remember = !_remember),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            value: _remember,
                                            onChanged: (v) => setState(() => _remember = v ?? true),
                                            activeColor: AppColors.primary,
                                            checkColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                            side: const BorderSide(color: AppColors.primary, width: 1.6),
                                          ),
                                          Text(
                                            'تذكرني',
                                            style: AppText.body(14, color: Colors.white, weight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: () => _soon('استعادة كلمة المرور'),
                                      child: Text(
                                        'نسيت كلمة المرور؟',
                                        style: AppText.body(
                                          14,
                                          color: const Color(0xFFFFB066),
                                          weight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withAlpha(40),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.error.withAlpha(120)),
                                    ),
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(color: Color(0xFFFFB4B4)),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                PrimaryButton(
                                  label: 'تسجيل الدخول',
                                  icon: Icons.arrow_forward_rounded,
                                  onPressed: _submit,
                                  loading: _loading,
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.white.withAlpha(50))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'أو سجّل بواسطة',
                              style: AppText.body(13, color: Colors.white70, weight: FontWeight.w700),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.white.withAlpha(50))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _SocialChip(icon: Icons.g_mobiledata_rounded, iconSize: 40, onTap: () => _soon('تسجيل الدخول بجوجل')),
                          const SizedBox(width: 14),
                          _SocialChip(icon: Icons.apple_rounded, onTap: () => _soon('تسجيل الدخول بأبل')),
                          const SizedBox(width: 14),
                          _SocialChip(icon: Icons.facebook_rounded, onTap: () => _soon('تسجيل الدخول بفيسبوك')),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('ليس لديك حساب؟', style: AppText.body(14, color: Colors.white)),
                          TextButton(
                            onPressed: () => context.go('/register'),
                            child: Text(
                              'إنشاء حساب جديد',
                              style: AppText.body(
                                14,
                                color: const Color(0xFFFF8A3D),
                                weight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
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

/// Dark / glass text field used on the login card.
class _DarkField extends StatelessWidget {
  const _DarkField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      cursorColor: AppColors.primary,
      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withAlpha(170), fontWeight: FontWeight.w600),
        floatingLabelStyle: const TextStyle(color: Color(0xFFFFB066), fontWeight: FontWeight.w700),
        prefixIcon: Icon(icon, color: const Color(0xFFFFB066)),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.black.withAlpha(90),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: _border(Colors.white.withAlpha(40)),
        focusedBorder: _border(AppColors.primary, 1.6),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.6),
        errorStyle: const TextStyle(color: Color(0xFFFFB4B4)),
      ),
    );
  }
}
/// Round glass social button.
class _SocialChip extends StatelessWidget {
  const _SocialChip({required this.icon, required this.onTap, this.iconSize = 28});

  final IconData icon;
  final double iconSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(22),
          border: Border.all(color: Colors.white.withAlpha(55)),
        ),
        child: Icon(icon, color: Colors.white, size: iconSize),
      ),
    );
  }
}