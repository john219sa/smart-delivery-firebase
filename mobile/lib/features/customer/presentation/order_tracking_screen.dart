import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/domain/order_status.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/customer/home');
    }
  }

  Future<void> _cancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الطلب؟'),
        content: const Text(
          'هيتم إلغاء الطلب، ولو دفعت من المحفظة هيرجعلك المبلغ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ref.read(customerRepositoryProvider).cancelOrder(widget.id);
      ref.invalidate(orderProvider(widget.id));
      ref.invalidate(ordersProvider);
      ref.invalidate(walletProvider);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(orderProvider(widget.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('تتبع الطلب', style: AppText.title(20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: _back,
        ),
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(orderProvider(widget.id)),
        ),
        data: (o) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            _StatusHero(order: o),
            const SizedBox(height: 14),
            if (o.status != 'CANCELLED' && o.status != 'REJECTED') ...[
              _Timeline(order: o),
              const SizedBox(height: 14),
            ],
            if (o.driverName != null) ...[
              _DriverCard(order: o),
              const SizedBox(height: 14),
            ],
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تفاصيل الطلب', style: AppText.title(17)),
                  const SizedBox(height: 10),
                  for (final line in o.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${line.quantity}×',
                              style: AppText.title(
                                12,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.name,
                                  style: AppText.body(
                                    14.5,
                                    color: AppColors.text,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                if (line.extras.isNotEmpty)
                                  Text(
                                    line.extras.join('، '),
                                    style: AppText.body(12),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            egp(line.lineTotal),
                            style: AppText.body(
                              14,
                              color: AppColors.text,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 24, color: AppColors.border),
                  PriceRow('المجموع', egp(o.subtotal)),
                  PriceRow(
                    'رسوم التوصيل',
                    o.deliveryFee == 0 ? 'مجاني' : egp(o.deliveryFee),
                  ),
                  if (o.discount > 0)
                    PriceRow(
                      'الخصم',
                      '- ${egp(o.discount)}',
                      color: AppColors.success,
                    ),
                  PriceRow(
                    'الإجمالي',
                    egp(o.total),
                    bold: true,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.payments_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        paymentLabel(o.paymentMethod),
                        style: AppText.body(13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(child: Text(o.street, style: AppText.body(13))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (o.status == 'PENDING')
              OutlinedButton.icon(
                onPressed: _cancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
                icon: const Icon(Icons.close_rounded),
                label: const Text('إلغاء الطلب'),
              ),
            if (o.status == 'DELIVERED' && !o.reviewed)
              PrimaryButton(
                label: 'قيّم تجربتك',
                icon: Icons.star_rounded,
                onPressed: () async {
                  final done = await showAppSheet<bool>(
                    context,
                    _ReviewSheet(
                      orderId: o.id,
                      hasDriver: o.driverName != null,
                    ),
                  );
                  if (done == true) ref.invalidate(orderProvider(widget.id));
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.order});

  final OrderDetails order;

  @override
  Widget build(BuildContext context) {
    final failed = order.status == 'CANCELLED' || order.status == 'REJECTED';
    final colors = failed
        ? const [Color(0xFF5A4A44), Color(0xFFE5484D)]
        : AppGradients.sunrise;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colors.last.withAlpha(90),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(50),
              shape: BoxShape.circle,
            ),
            child: Icon(
              statusIcon(order.status),
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusLabel(order.status),
                  style: AppText.title(19, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  order.restaurantName,
                  style: AppText.body(
                    14,
                    color: Colors.white,
                    weight: FontWeight.w700,
                  ),
                ),
                Text(
                  'طلب #${shortId(order.id)} · ${formatTime(order.createdAt)}',
                  style: AppText.body(12.5, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});

  final OrderDetails order;

  @override
  Widget build(BuildContext context) {
    final times = {for (final h in order.history) h.status: h.changedAt};
    final current = orderSteps.indexOf(order.status);

    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < orderSteps.length; i++)
            _TimelineRow(
              title: stepTitle(orderSteps[i]),
              time: times[orderSteps[i]],
              done: i <= current,
              current: i == current,
              last: i == orderSteps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.time,
    required this.done,
    required this.current,
    required this.last,
  });

  final String title;
  final DateTime? time;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: current ? 30 : 24,
                  height: current ? 30 : 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: done
                        ? const LinearGradient(colors: AppGradients.button)
                        : null,
                    color: done ? null : const Color(0xFFEFE6DC),
                    boxShadow: current
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withAlpha(110),
                              blurRadius: 12,
                            ),
                          ]
                        : const [],
                  ),
                  child: Icon(
                    done ? Icons.check_rounded : Icons.circle,
                    size: done ? 17 : 8,
                    color: done ? Colors.white : const Color(0xFFD5C7B8),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 3,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.primary.withAlpha(120)
                            : const Color(0xFFEFE6DC),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppText.body(
                        14.5,
                        color: done ? AppColors.text : AppColors.textMuted,
                        weight: current ? FontWeight.w900 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (time != null)
                    Text(formatTime(time!), style: AppText.body(12.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.order});

  final OrderDetails order;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: AppGradients.button),
            ),
            child: const Icon(
              Icons.two_wheeler_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.driverName!, style: AppText.title(16)),
                Text('سائق التوصيل', style: AppText.body(13)),
              ],
            ),
          ),
          if (order.driverPhone != null)
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: order.driverPhone!));
                showSnack(context, 'تم نسخ رقم السائق');
              },
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.success.withAlpha(28),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.call_rounded, color: AppColors.success),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet({required this.orderId, required this.hasDriver});

  final String orderId;
  final bool hasDriver;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  final _comment = TextEditingController();
  int _restaurant = 5;
  int _driver = 5;
  bool _loading = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ref
          .read(customerRepositoryProvider)
          .review(
            widget.orderId,
            restaurantRating: _restaurant,
            driverRating: widget.hasDriver ? _driver : null,
            comment: _comment.text.trim(),
          );
      ref.invalidate(restaurantsProvider);
      if (mounted) {
        showSnack(context, 'شكراً لتقييمك 🧡');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('قيّم تجربتك', style: AppText.title(21)),
        const SizedBox(height: 14),
        Text('المطعم', style: AppText.title(15)),
        _Stars(
          value: _restaurant,
          onChanged: (v) => setState(() => _restaurant = v),
        ),
        if (widget.hasDriver) ...[
          const SizedBox(height: 10),
          Text('السائق', style: AppText.title(15)),
          _Stars(value: _driver, onChanged: (v) => setState(() => _driver = v)),
        ],
        const SizedBox(height: 12),
        AppTextField(
          controller: _comment,
          label: 'تعليق (اختياري)',
          icon: Icons.chat_bubble_outline_rounded,
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'إرسال التقييم',
          onPressed: _submit,
          loading: _loading,
        ),
      ],
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            onTap: () => onChanged(i),
            child: Padding(
              padding: const EdgeInsets.only(left: 6, top: 4, bottom: 4),
              child: Icon(
                i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                color: AppColors.warning,
                size: 40,
              ),
            ),
          ),
      ],
    );
  }
}
