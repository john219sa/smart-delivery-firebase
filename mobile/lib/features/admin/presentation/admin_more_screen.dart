import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class AdminMoreScreen extends ConsumerWidget {
  const AdminMoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    Widget tile(IconData icon, String title, String subtitle, String route) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            onTap: () => context.push(route),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), shape: BoxShape.circle),
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.title(16.5)),
                      Text(subtitle, style: AppText.body(13)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text('المزيد', style: AppText.title(26)),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: AppGradients.button),
                  ),
                  child: Text(userInitial(user?.fullName ?? ''), style: AppText.title(24, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.fullName ?? '', style: AppText.title(17)),
                      Text(user?.email ?? '', style: AppText.body(13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          tile(Icons.category_rounded, 'التصنيفات', 'إضافة وحذف تصنيفات المطاعم', '/admin/categories'),
          tile(Icons.local_offer_rounded, 'الكوبونات', 'إنشاء أكواد الخصم وتفعيلها', '/admin/coupons'),
          tile(Icons.support_agent_rounded, 'تذاكر الدعم', 'متابعة مشاكل المستخدمين', '/admin/tickets'),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}