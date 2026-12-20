import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

class DriverProfileScreen extends ConsumerWidget {
  const DriverProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final profile = ref.watch(driverProfileProvider).value;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text('حسابي', style: AppText.title(26)),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: AppGradients.button),
                  ),
                  child: Text(userInitial(user?.fullName ?? ''), style: AppText.title(28, color: Colors.white)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.fullName ?? '', style: AppText.title(18)),
                      Text(user?.email ?? '', style: AppText.body(13)),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(user?.phone ?? '', style: AppText.body(13)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.delivery_dining_rounded,
                  label: 'توصيلة تمت',
                  value: '${profile?.deliveries ?? 0}',
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  icon: Icons.star_rounded,
                  label: 'التقييم',
                  value: (profile?.ratingAvg ?? 0) == 0 ? 'جديد' : profile!.ratingAvg.toStringAsFixed(1),
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), shape: BoxShape.circle),
                  child: const Icon(Icons.two_wheeler_rounded, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مركبتي', style: AppText.title(16)),
                      Text('${profile?.vehicleType ?? ''} · ${profile?.plateNumber ?? ''}', style: AppText.body(13.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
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