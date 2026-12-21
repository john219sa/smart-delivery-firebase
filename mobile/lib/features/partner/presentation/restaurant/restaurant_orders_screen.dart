import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/data/partner_models.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

const _groups = [
  ('جديدة', ['PENDING']),
  ('قيد التنفيذ', ['ACCEPTED', 'PREPARING', 'READY', 'PICKED_UP', 'ON_THE_WAY']),
  ('المكتملة', ['DELIVERED', 'CANCELLED', 'REJECTED']),
];

class RestaurantOrdersScreen extends ConsumerStatefulWidget {
  const RestaurantOrdersScreen({super.key});

  @override
  ConsumerState<RestaurantOrdersScreen> createState() => _RestaurantOrdersScreenState();
}

class _RestaurantOrdersScreenState extends ConsumerState<RestaurantOrdersScreen> {
  int _tab = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 8), (_) => ref.invalidate(ownerOrdersProvider));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int _count(List<OwnerOrderSummary> all, List<String> statuses) =>
      all.where((o) => statuses.contains(o.status)).length;

  @override
  Widget build(BuildContext context) {
    // Alert when a new order arrives
    ref.listen<AsyncValue<List<OwnerOrderSummary>>>(ownerOrdersProvider, (previous, next) {
      final before = previous?.value;
      final after = next.value;
      if (before == null || after == null) return;
      if (_count(after, ['PENDING']) > _count(before, ['PENDING'])) {
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.alert);
        showSnack(context, 'وصلك طلب جديد! 🔔');
      }
    });

    final orders = ref.watch(ownerOrdersProvider);
    final all = orders.value ?? const <OwnerOrderSummary>[];
    final visible = all.where((o) => _groups[_tab].$2.contains(o.status)).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text('الطلبات', style: AppText.title(26)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                for (var i = 0; i < _groups.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GestureDetector(
                        onTap: () => setState(() => _tab = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: _tab == i ? AppColors.primary : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _tab == i ? AppColors.text : AppColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _groups[i].$1,
                                style: AppText.body(
                                  13,
                                  color: _tab == i ? Colors.white : AppColors.text,
                                  weight: FontWeight.w800,
                                ),
                              ),
                              if (_count(all, _groups[i].$2) > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: i == 0 ? AppColors.primary : AppColors.textMuted.withAlpha(60),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${_count(all, _groups[i].$2)}',
                                    style: AppText.body(11.5, color: Colors.white, weight: FontWeight.w900),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                ref.invalidate(ownerOrdersProvider);
                try {
                  await ref.read(ownerOrdersProvider.future);
                } catch (_) {}
              },
              child: orders.when(
                loading: () => const LoadingView(),
                error: (e, _) => ListView(
                  children: [ErrorView(error: e, onRetry: () => ref.invalidate(ownerOrdersProvider))],
                ),
                data: (_) => visible.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 60),
                          EmptyView(
                            icon: Icons.receipt_long_rounded,
                            title: 'مفيش طلبات هنا',
                            subtitle: 'الطلبات الجديدة بتظهر لحظياً',
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: visible.length,
                        itemBuilder: (context, i) => _OrderCard(order: visible[i]),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.order});

  final OwnerOrderSummary order;

  Future<void> _set(BuildContext context, WidgetRef ref, String status) async {
    try {
      await ref.read(partnerRepositoryProvider).updateOrderStatus(order.id, status);
      ref.invalidate(ownerOrdersProvider);
      ref.invalidate(ownerOrderProvider(order.id));
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('رفض الطلب؟'),
        content: const Text('العميل هيتبلغ، ولو دفع من المحفظة هيرجعله المبلغ.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('رجوع')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('رفض')),
        ],
      ),
    );
    if (ok == true && context.mounted) await _set(context, ref, 'REJECTED');
  }

  Widget? _actions(BuildContext context, WidgetRef ref) {
    switch (order.status) {
      case 'PENDING':
        return Row(
          children: [
            Expanded(
              child: ActionButton(
                label: 'رفض',
                outlined: true,
                color: AppColors.error,
                onTap: () => _reject(context, ref),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: ActionButton(label: 'قبول الطلب', onTap: () => _set(context, ref, 'ACCEPTED'))),
          ],
        );
      case 'ACCEPTED':
        return ActionButton(label: 'بدء التحضير', onTap: () => _set(context, ref, 'PREPARING'));
      case 'PREPARING':
        return ActionButton(label: 'الطلب جاهز للاستلام', onTap: () => _set(context, ref, 'READY'));
      case 'READY':
        return Row(
          children: [
            const Icon(Icons.two_wheeler_rounded, color: AppColors.textMuted, size: 20),
            const SizedBox(width: 6),
            Text('في انتظار السائق', style: AppText.body(13.5, weight: FontWeight.w700)),
          ],
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = _actions(context, ref);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => showAppSheet<void>(context, OwnerOrderSheet(orderId: order.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(order.customerName, style: AppText.title(17))),
                StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 6),
            Text('طلب #${shortId(order.id)} · ${formatTime(order.createdAt)}', style: AppText.body(12.5)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('${order.itemsCount} وجبة · ${paymentLabel(order.paymentMethod)}',
                    style: AppText.body(13.5, color: AppColors.text, weight: FontWeight.w600)),
                const Spacer(),
                Text(egp(order.total), style: AppText.title(16, color: AppColors.primaryDark)),
              ],
            ),
            if (actions != null) ...[const SizedBox(height: 12), actions],
          ],
        ),
      ),
    );
  }
}

class OwnerOrderSheet extends ConsumerWidget {
  const OwnerOrderSheet({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ownerOrderProvider(orderId));

    return async.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(ownerOrderProvider(orderId))),
      data: (o) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('طلب #${shortId(o.id)}', style: AppText.title(21))),
              StatusBadge(status: o.status),
            ],
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(o.customerName, style: AppText.title(15.5)),
                    const Spacer(),
                    if (o.customerPhone != null)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(o.customerPhone!, style: AppText.body(13)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(o.street, style: AppText.body(14, color: AppColors.text))),
                  ],
                ),
                if ((o.notes ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withAlpha(30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.sticky_note_2_rounded, color: AppColors.warning, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(o.notes!, style: AppText.body(13.5, color: AppColors.text, weight: FontWeight.w700))),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final line in o.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('${line.quantity}×', style: AppText.title(12.5, color: AppColors.primaryDark)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(line.name, style: AppText.body(15, color: AppColors.text, weight: FontWeight.w700)),
                        if (line.extras.isNotEmpty) Text(line.extras.join('، '), style: AppText.body(12.5)),
                      ],
                    ),
                  ),
                  Text(egp(line.lineTotal), style: AppText.body(14, color: AppColors.text, weight: FontWeight.w700)),
                ],
              ),
            ),
          const Divider(height: 24, color: AppColors.border),
          PriceRow('المجموع', egp(o.subtotal)),
          PriceRow('رسوم التوصيل', egp(o.deliveryFee)),
          PriceRow('الإجمالي', egp(o.total), bold: true, color: AppColors.primaryDark),
          const SizedBox(height: 4),
          Text('الدفع: ${paymentLabel(o.paymentMethod)}', style: AppText.body(13)),
        ],
      ),
    );
  }
}