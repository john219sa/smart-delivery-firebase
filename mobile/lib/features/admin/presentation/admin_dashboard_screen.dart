import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/admin/application/admin_providers.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  Color _roleColor(String role) => switch (role) {
        'CUSTOMER' => AppColors.primary,
        'RESTAURANT' => AppColors.warning,
        'DRIVER' => AppColors.success,
        _ => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(adminStatsProvider);
    final orders = ref.watch(adminOrdersProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(adminStatsProvider);
          ref.invalidate(adminOrdersProvider);
          try {
            await ref.read(adminStatsProvider.future);
          } catch (_) {}
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text('لوحة التحكم', style: AppText.title(26)),
            Text('نظرة عامة على وصلت', style: AppText.body(14)),
            const SizedBox(height: 14),
            stats.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminStatsProvider)),
              data: (s) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (s.pending > 0) ...[
                    GestureDetector(
                      onTap: () => context.go('/admin/applications'),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: AppGradients.sunset,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: AppColors.primary.withAlpha(90), blurRadius: 18, offset: const Offset(0, 8)),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(color: Colors.white.withAlpha(55), shape: BoxShape.circle),
                              child: const Icon(Icons.verified_user_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${s.pending} طلب انضمام بينتظر مراجعتك',
                                      style: AppText.title(16, color: Colors.white)),
                                  Text('${s.pendingRestaurants} مطعم · ${s.pendingDrivers} سائق',
                                      style: AppText.body(13, color: Colors.white70)),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      StatTile(icon: Icons.people_alt_rounded, label: 'المستخدمين', value: '${s.totalUsers}'),
                      StatTile(
                        icon: Icons.today_rounded,
                        label: 'طلبات النهارده',
                        value: '${s.ordersToday}',
                        color: AppColors.warning,
                      ),
                      StatTile(
                        icon: Icons.receipt_long_rounded,
                        label: 'إجمالي الطلبات',
                        value: '${s.ordersTotal}',
                        color: const Color(0xFF2F7BEA),
                      ),
                      StatTile(
                        icon: Icons.payments_rounded,
                        label: 'إجمالي الإيراد',
                        value: egp(s.revenue),
                        color: AppColors.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('المستخدمين حسب النوع', style: AppText.title(18)),
                  const SizedBox(height: 10),
                  AppCard(
                    child: Column(
                      children: [
                        for (final u in s.users)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Text(roleLabel(u.role), style: AppText.body(14, color: AppColors.text, weight: FontWeight.w700)),
                                    const Spacer(),
                                    Text('${u.count}', style: AppText.title(15)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Stack(
                                    children: [
                                      Container(height: 8, color: _roleColor(u.role).withAlpha(30)),
                                      FractionallySizedBox(
                                        widthFactor: s.totalUsers == 0 ? 0 : u.count / s.totalUsers,
                                        child: Container(height: 8, color: _roleColor(u.role)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('آخر الطلبات', style: AppText.title(18)),
            const SizedBox(height: 10),
            orders.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminOrdersProvider)),
              data: (list) => list.isEmpty
                  ? const EmptyView(icon: Icons.receipt_long_rounded, title: 'مفيش طلبات لسه')
                  : Column(
                      children: [
                        for (final o in list)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: AppCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(o.restaurantName, style: AppText.title(15.5))),
                                      StatusBadge(status: o.status),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text('${o.customerName} · ${formatTime(o.createdAt)}', style: AppText.body(12.5)),
                                      const Spacer(),
                                      Text(egp(o.total), style: AppText.title(14.5, color: AppColors.primaryDark)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}