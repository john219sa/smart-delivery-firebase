import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/customer/domain/order_status.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/data/partner_models.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

// لازم يكون نفس الرقم في _maxActiveOrders جوه partner_repository.dart
const _maxActive = 3;

class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen> {
  Future<void> _toggle(bool online) async {
    try {
      await ref.read(partnerRepositoryProvider).setOnline(online);
      ref.invalidate(driverProfileProvider);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<DriverOrder>>>(availableOrdersProvider, (
      previous,
      next,
    ) {
      final before = previous?.value?.length;
      final after = next.value?.length;
      if (before == null || after == null) return;
      if (after > before) {
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.alert);
        showSnack(context, 'فيه طلب جديد قريب منك! 🛵');
      }
    });

    final profile = ref.watch(driverProfileProvider).value;
    final online = profile?.isOnline ?? false;
    final current = ref.watch(currentDeliveriesProvider);
    final available = online ? ref.watch(availableOrdersProvider) : null;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(driverProfileProvider);
          try {
            await ref.read(driverProfileProvider.future);
          } catch (_) {}
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text(
              'أهلاً ${profile?.fullName.split(' ').first ?? ''} 👋',
              style: AppText.title(24),
            ),
            Text('جاهز تكسب النهارده؟', style: AppText.body(14)),
            const SizedBox(height: 14),
            SwitchCard(
              icon: Icons.two_wheeler_rounded,
              title: online ? 'متاح للطلبات' : 'غير متاح',
              subtitle: online
                  ? 'بتستقبل الطلبات القريبة'
                  : 'شغّل الزرار عشان تبدأ',
              value: online,
              onChanged: _toggle,
            ),
            const SizedBox(height: 18),
            if (!online)
              const EmptyView(
                icon: Icons.bedtime_rounded,
                title: 'إنت دلوقتي أوفلاين',
                subtitle: 'فعّل "متاح للطلبات" عشان تشوف الطلبات الجاهزة',
              )
            else
              current.when(
                loading: () => const LoadingView(),
                error: (e, _) => ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(currentDeliveriesProvider),
                ),
                data: (orders) {
                  final canTakeMore = orders.length < _maxActive;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (orders.isNotEmpty) ...[
                        Text(
                          'توصيلاتك الحالية (${orders.length}/$_maxActive)',
                          style: AppText.title(18),
                        ),
                        const SizedBox(height: 10),
                        for (final o in orders)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _CurrentCard(order: o),
                          ),
                      ],
                      if (!canTakeMore)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withAlpha(32),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_rounded,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'وصلت للحد الأقصى ($_maxActive طلبات)، سلّم طلب عشان تاخد طلبات جديدة',
                                  style: AppText.body(
                                    13.5,
                                    color: AppColors.text,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        available!.when(
                          loading: () => const LoadingView(),
                          error: (e, _) => ErrorView(
                            error: e,
                            onRetry: () =>
                                ref.invalidate(availableOrdersProvider),
                          ),
                          data: (list) => list.isEmpty
                              ? (orders.isEmpty
                                    ? const EmptyView(
                                        icon: Icons.search_rounded,
                                        title: 'مفيش طلبات دلوقتي',
                                        subtitle:
                                            'هننبّهك أول ما يجهز طلب جديد',
                                      )
                                    : const SizedBox.shrink())
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'طلبات جاهزة للتوصيل',
                                      style: AppText.title(18),
                                    ),
                                    const SizedBox(height: 10),
                                    for (final o in list)
                                      _AvailableCard(order: o),
                                  ],
                                ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _AvailableCard extends ConsumerWidget {
  const _AvailableCard({required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.storefront_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(order.restaurantName, style: AppText.title(17)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(30),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '+ ${egp(order.deliveryFee)}',
                    style: AppText.body(
                      13,
                      color: AppColors.success,
                      weight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.textMuted,
                  size: 19,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.street,
                    style: AppText.body(13.5, color: AppColors.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${order.items.fold(0, (s, l) => s + l.quantity)} وجبة · ${paymentLabel(order.paymentMethod)} · ${egp(order.total)}',
              style: AppText.body(13),
            ),
            const SizedBox(height: 12),
            ActionButton(
              label: 'قبول الطلب',
              onTap: () async {
                try {
                  await ref
                      .read(partnerRepositoryProvider)
                      .acceptOrder(order.id);
                } on ApiException catch (e) {
                  if (context.mounted) showSnack(context, e.message);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentCard extends ConsumerWidget {
  const _CurrentCard({required this.order});

  final DriverOrder order;

  ({String label, String next})? get _next => switch (order.status) {
    'READY' => (label: 'استلمت الطلب من المطعم', next: 'PICKED_UP'),
    'PICKED_UP' => (label: 'بدأت التوصيل', next: 'ON_THE_WAY'),
    'ON_THE_WAY' => (label: 'تم تسليم الطلب', next: 'DELIVERED'),
    _ => null,
  };

  Future<void> _advance(
    BuildContext context,
    WidgetRef ref,
    String next,
  ) async {
    try {
      await ref.read(partnerRepositoryProvider).driverStatus(order.id, next);
      ref.invalidate(driverProfileProvider);
      ref.invalidate(earningsProvider);
      if (next == 'DELIVERED' && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('تم التوصيل 🎉'),
            content: Text(
              'ألف مبروك! كسبت ${egp(order.deliveryFee)} من الطلب ده.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('تمام'),
              ),
            ],
          ),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = _next;
    final cash = order.paymentMethod == 'CASH';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: AppGradients.sunrise,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(90),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(50),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusIcon(order.status),
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.status == 'READY'
                          ? 'روح المطعم واستلم الطلب'
                          : statusLabel(order.status),
                      style: AppText.title(17, color: Colors.white),
                    ),
                    Text(
                      '${order.restaurantName} · طلب #${shortId(order.id)}',
                      style: AppText.body(13, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(
                icon: Icons.storefront_rounded,
                title: 'من',
                text: order.restaurantName,
              ),
              const SizedBox(height: 10),
              _InfoRow(
                icon: Icons.person_rounded,
                title: 'العميل',
                text: order.customerName,
              ),
              if (order.customerPhone != null) ...[
                const SizedBox(height: 10),
                _InfoRow(
                  icon: Icons.call_rounded,
                  title: 'الموبايل',
                  text: order.customerPhone!,
                  ltr: true,
                  onTap: () {
                    Clipboard.setData(
                      ClipboardData(text: order.customerPhone!),
                    );
                    showSnack(context, 'تم نسخ رقم العميل');
                  },
                ),
              ],
              const SizedBox(height: 10),
              _InfoRow(
                icon: Icons.location_on_rounded,
                title: 'العنوان',
                text: order.street,
              ),
              if ((order.notes ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                _InfoRow(
                  icon: Icons.sticky_note_2_rounded,
                  title: 'ملاحظات',
                  text: order.notes!,
                ),
              ],
              const Divider(height: 22, color: AppColors.border),
              for (final l in order.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '${l.quantity}× ${l.name}',
                    style: AppText.body(
                      14,
                      color: AppColors.text,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              if (cash)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withAlpha(32),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.payments_rounded,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'حصّل من العميل ${egp(order.total)} كاش',
                          style: AppText.body(
                            14,
                            color: AppColors.text,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Text(
                  'مدفوع من المحفظة، مفيش تحصيل',
                  style: AppText.body(
                    13.5,
                    color: AppColors.success,
                    weight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        if (next != null) ...[
          const SizedBox(height: 14),
          ActionButton(
            label: next.label,
            onTap: () => _advance(context, ref, next.next),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.text,
    this.ltr = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final bool ltr;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Text(
      text,
      style: AppText.body(14.5, color: AppColors.text, weight: FontWeight.w700),
    );
    return GestureDetector(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          SizedBox(width: 62, child: Text(title, style: AppText.body(13))),
          Expanded(
            child: ltr
                ? Directionality(
                    textDirection: TextDirection.ltr,
                    child: content,
                  )
                : content,
          ),
        ],
      ),
    );
  }
}
