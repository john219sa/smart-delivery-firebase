import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/art/illustrations.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/validators.dart';
import 'package:smart_delivery/core/widgets/app_image.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/auth/domain/app_user.dart';
import 'package:smart_delivery/features/auth/domain/register_data.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserRole _role = UserRole.customer;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String get _subtitle => switch (_role) {
        UserRole.restaurant => 'اعرض مطعمك واستقبل الطلبات',
        UserRole.driver => 'وصّل الطلبات واكسب',
        _ => 'اطلب أكلك المفضل بضغطة زرار',
      };

  String get _nameLabel =>
      _role == UserRole.restaurant ? 'اسم المسؤول عن المطعم' : 'الاسم الكامل';

  IconData get _avatarIcon => switch (_role) {
        UserRole.restaurant => Icons.storefront_rounded,
        UserRole.driver => Icons.two_wheeler_rounded,
        _ => Icons.person_rounded,
      };

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.selectionClick();
    context.push(
      '/otp',
      extra: RegisterData(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
        role: _role,
      ),
    );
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
              AppAssets.splashMeal,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fitWidth,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stack) =>
                  const FittedBox(child: BurgerArt(size: 300)),
            ),
            // dark gradient so the form stays readable
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF000000),
                    Color(0xF2000000),
                    Color(0xCC000000),
                    Color(0x99000000),
                  ],
                  stops: [0.0, 0.4, 0.75, 1.0],
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 36),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => context.go('/login'),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withAlpha(22),
                              border: Border.all(color: Colors.white.withAlpha(55)),
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'إنشاء',
                        textAlign: TextAlign.center,
                        style: AppText.title(32, color: Colors.white),
                      ),
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (rect) => const LinearGradient(
                          colors: [Color(0xFFFFB066), Color(0xFFFF5A14)],
                        ).createShader(rect),
                        child: Text(
                          'حساب جديد',
                          textAlign: TextAlign.center,
                          style: AppText.title(38, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          _subtitle,
                          key: ValueKey(_role),
                          textAlign: TextAlign.center,
                          style: AppText.body(15, color: Colors.white.withAlpha(200), weight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _RoleSelector(role: _role, onChanged: (r) => setState(() => _role = r)),
                      const SizedBox(height: 22),
                      Center(child: _AvatarPicker(icon: _avatarIcon, roleKey: _role)),
                      if (_role != UserRole.customer) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withAlpha(35),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.warning.withAlpha(110)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_user_outlined, color: AppColors.warning, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'حساب ${_role.label} بيتراجع من الإدارة قبل التفعيل',
                                  style: AppText.body(13, color: Colors.white, weight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // glass card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.white.withAlpha(45)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _DarkField(
                                  controller: _name,
                                  label: _nameLabel,
                                  icon: Icons.person_outline_rounded,
                                  textInputAction: TextInputAction.next,
                                  validator: Validators.name,
                                ),
                                const SizedBox(height: 14),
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
                                  controller: _phone,
                                  label: 'رقم الهاتف (مثال: +201001234567)',
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  validator: Validators.phone,
                                ),
                                const SizedBox(height: 14),
                                _DarkField(
                                  controller: _password,
                                  label: 'كلمة المرور',
                                  icon: Icons.lock_outline_rounded,
                                  obscure: _obscure,
                                  textInputAction: TextInputAction.next,
                                  validator: Validators.password,
                                  suffix: IconButton(
                                    icon: Icon(
                                      _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      color: Colors.white70,
                                    ),
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _DarkField(
                                  controller: _confirm,
                                  label: 'تأكيد كلمة المرور',
                                  icon: Icons.lock_outline_rounded,
                                  obscure: _obscure,
                                  textInputAction: TextInputAction.done,
                                  validator: (v) => v == _password.text ? null : 'كلمتين السر مش متطابقين',
                                ),
                                const SizedBox(height: 22),
                                PrimaryButton(
                                  label: 'إنشاء الحساب',
                                  icon: Icons.arrow_forward_rounded,
                                  onPressed: _continue,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('لديك حساب بالفعل؟', style: AppText.body(14, color: Colors.white)),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: Text(
                              'تسجيل الدخول',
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

/// Dark / glass text field.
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

// Three big cards that make the account type obvious
class _RoleSelector extends StatelessWidget {
  const _RoleSelector({required this.role, required this.onChanged});

  final UserRole role;
  final ValueChanged<UserRole> onChanged;

  static const _items = [
    (UserRole.customer, 'عميل', 'أطلب أكلي', Icons.fastfood_rounded),
    (UserRole.restaurant, 'مطعم', 'أبيع أكلي', Icons.storefront_rounded),
    (UserRole.driver, 'سائق', 'أوصّل طلبات', Icons.two_wheeler_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final item in _items)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _RoleCard(
                label: item.$2,
                hint: item.$3,
                icon: item.$4,
                selected: role == item.$1,
                onTap: () => onChanged(item.$1),
              ),
            ),
          ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.label,
    required this.hint,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedScale(
        scale: selected ? 1 : 0.96,
        duration: const Duration(milliseconds: 220),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 12),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: AppGradients.button,
                  )
                : null,
            color: selected ? null : Colors.white.withAlpha(18),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? Colors.white.withAlpha(150) : Colors.white.withAlpha(45),
              width: selected ? 1.6 : 1.2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(130),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? Colors.white.withAlpha(60) : AppColors.primary.withAlpha(40),
                      ),
                      child: Icon(
                        icon,
                        color: selected ? Colors.white : const Color(0xFFFFB066),
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(label, style: AppText.title(15, color: Colors.white)),
                    Text(
                      hint,
                      style: AppText.body(11.5, color: selected ? Colors.white70 : Colors.white54),
                    ),
                  ],
                ),
              ),
              if (selected)
                PositionedDirectional(
                  top: -8,
                  end: -2,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withAlpha(60), blurRadius: 6),
                      ],
                    ),
                    child: const Icon(Icons.check_rounded, color: AppColors.primaryDark, size: 16),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({required this.icon, required this.roleKey});

  final IconData icon;
  final UserRole roleKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withAlpha(20),
              border: Border.all(color: AppColors.primary, width: 2.5),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withAlpha(110), blurRadius: 26, offset: const Offset(0, 8)),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(
                icon,
                key: ValueKey(roleKey),
                size: 52,
                color: const Color(0xFFFFB066),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 2,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: AppGradients.button),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}