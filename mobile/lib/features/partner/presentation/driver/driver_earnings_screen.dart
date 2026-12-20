import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

class DriverEarningsScreen extends ConsumerWidget {
  const DriverEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earnings = ref.watch(earningsProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(earningsProvider);
          try {
            await ref.read(earningsProvider.future);
          } catch (_) {}
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text('الأرباح', style: AppText.title(26)),
            const SizedBox(height: 14),
            earnings.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(earningsProvider)),
              data: (e) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xFF3A2218), Color(0xFFFF6B2C)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(color: AppColors.primary.withAlpha(80), blurRadius: 22, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الرصيد المتاح', style: AppText.body(14, color: Colors.white70, weight: FontWeight.w700)),
                        Text(egp(e.balance), style: AppText.display(44)),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 150,
                          child: ActionButton(
                            label: 'سحب الأرباح',
                            onTap: () => showAppSheet<void>(context, WithdrawSheet(balance: e.balance)),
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
                          icon: Icons.today_rounded,
                          label: 'أرباح النهارده',
                          value: egp(e.today),
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatTile(
                          icon: Icons.savings_rounded,
                          label: 'إجمالي الأرباح',
                          value: egp(e.total),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('آخر العمليات', style: AppText.title(18)),
                  const SizedBox(height: 10),
                  if (e.transactions.isEmpty)
                    const EmptyView(
                      icon: Icons.receipt_long_rounded,
                      title: 'مفيش عمليات لسه',
                      subtitle: 'أرباح كل توصيلة هتظهر هنا',
                    )
                  else
                    for (final t in e.transactions.take(30))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: (t.type == 'EARNING' ? AppColors.success : AppColors.warning).withAlpha(28),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  t.type == 'EARNING' ? Icons.south_west_rounded : Icons.north_east_rounded,
                                  color: t.type == 'EARNING' ? AppColors.success : AppColors.warning,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.type == 'EARNING' ? 'أرباح توصيل' : 'سحب',
                                      style: AppText.title(15),
                                    ),
                                    Text(formatDate(t.createdAt), style: AppText.body(12)),
                                  ],
                                ),
                              ),
                              Text(
                                '${t.type == 'EARNING' ? '+' : '-'} ${egp(t.amount)}',
                                style: AppText.title(15.5, color: t.type == 'EARNING' ? AppColors.success : AppColors.warning),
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