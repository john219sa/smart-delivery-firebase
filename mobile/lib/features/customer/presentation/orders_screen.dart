import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('طلباتي', style: AppText.title(26)),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                ref.invalidate(ordersProvider);
                try {
                  await ref.read(ordersProvider.future);
                } catch (_) {}
              },
              child: orders.when(
                loading: () => const LoadingView(),
                error: (e, _) => ListView(
                  children: [ErrorView(error: e, onRetry: () => ref.invalidate(ordersProvider))],
                ),
                data: (list) => list.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 60),
                          EmptyView(
                            icon: Icons.receipt_long_rounded,
                            title: 'لسه معندكش طلبات',
                            subtitle: 'أول طلب ليك هيظهر هنا',
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final o = list[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AppCard(
                              onTap: () => context.push('/customer/order/${o.id}'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(o.restaurantName, style: AppText.title(17))),
                                      StatusBadge(status: o.status),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'طلب #${shortId(o.id)} · ${formatDate(o.createdAt)}',
                                    style: AppText.body(12.5),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text('${o.itemsCount} وجبة', style: AppText.body(13.5, color: AppColors.text, weight: FontWeight.w600)),
                                      const Spacer(),
                                      Text(egp(o.total), style: AppText.title(16, color: AppColors.primaryDark)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}