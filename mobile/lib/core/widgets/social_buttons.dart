import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/widgets/google_button.dart';

class SocialButtons extends StatelessWidget {
  const SocialButtons({super.key, required this.onTap});

  final void Function(String provider) onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Circle(onTap: () => onTap('جوجل'), child: const GoogleLogo(size: 26)),
        const SizedBox(width: 18),
        _Circle(onTap: () => onTap('آبل'), child: const Icon(Icons.apple, size: 30, color: Colors.black)),
        const SizedBox(width: 18),
        _Circle(
          onTap: () => onTap('فيسبوك'),
          child: const Icon(Icons.facebook, size: 30, color: Color(0xFF1877F2)),
        ),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 58,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withAlpha(30), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: child,
      ),
    );
  }
}