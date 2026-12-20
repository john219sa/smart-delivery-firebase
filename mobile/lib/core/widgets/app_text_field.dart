import 'package:material_ui/material_ui.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';

// Pill-shaped field with the label as a placeholder
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.suffix,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final TextInputAction? textInputAction;

  OutlineInputBorder _border(Color color, {double width = 1.1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      textInputAction: textInputAction,
      cursorColor: AppColors.primary,
      style: AppText.body(15, color: AppColors.text, weight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: AppText.body(14.5, color: const Color(0xFF9C9086)),
        prefixIcon: icon == null ? null : Icon(icon, color: AppColors.text, size: 22),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFFFFCF8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        border: _border(const Color(0xFFE8D9C8)),
        enabledBorder: _border(const Color(0xFFE8D9C8)),
        focusedBorder: _border(AppColors.primary, width: 1.8),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, width: 1.8),
      ),
    );
  }
}