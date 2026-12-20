import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

class RestaurantDashboardScreen extends ConsumerWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final stats = ref.watch(ownerStatsProvider);
    final wallet = ref.watch(walletProvider);
    final reviews = ref.watch(ownerReviewsProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(ownerStatsProvider);
          ref.invalidate(walletProvider);
          ref.invalidate(ownerReviewsProvider);
          try {
            await ref.read(ownerStatsProvider.future);
          } catch (_) {}
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text('لوحتي', style: AppText.title(26)),
            Text('أهلاً ${user?.fullName ?? ''}', style: AppText.body(14)),
            const SizedBox(height: 14),
            stats.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(ownerStatsProvider)),
              data: (s) => GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  StatTile(icon: Icons.receipt_long_rounded, label: 'طلبات النهارده', value: '${s.totalOrders}'),
                  StatTile(
                    icon: Icons.check_circle_rounded,
                    label: 'تم توصيلها',
                    value: '${s.delivered}',
                    color: AppColors.success,
                  ),
                  StatTile(
                    icon: Icons.payments_rounded,
                    label: 'إيراد النهارده',
                    value: egp(s.revenue),
                    color: AppColors.warning,
                  ),
                  StatTile(
                    icon: Icons.hourglass_top_rounded,
                    label: 'في انتظار الرد',
                    value: '${s.byStatus.where((e) => e.status == 'PENDING').fold(0, (a, e) => a + e.count)}',
                    color: AppColors.error,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            wallet.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (w) => AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), shape: BoxShape.circle),
                      child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('رصيد المحفظة', style: AppText.body(13)),
                          Text(egp(w.balance), style: AppText.title(22, color: AppColors.primaryDark)),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: ActionButton(
                        label: 'سحب',
                        onTap: () => showAppSheet<void>(context, WithdrawSheet(balance: w.balance)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('آخر التقييمات', style: AppText.title(18)),
            const SizedBox(height: 10),
            reviews.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(ownerReviewsProvider)),
              data: (list) => list.isEmpty
                  ? const EmptyView(
                      icon: Icons.star_outline_rounded,
                      title: 'لسه مفيش تقييمات',
                      subtitle: 'تقييمات العملاء هتظهر هنا',
                    )
                  : Column(
                      children: [
                        for (final r in list.take(6))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: AppCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(r.customerName, style: AppText.title(15))),
                                      RatingPill(rating: r.rating.toDouble()),
                                    ],
                                  ),
                                  if ((r.comment ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(r.comment!, style: AppText.body(14, color: AppColors.text)),
                                  ],
                                  const SizedBox(height: 4),
                                  Text('${r.restaurant} · ${formatDate(r.createdAt)}', style: AppText.body(12)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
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
      ),
    );
  }
}