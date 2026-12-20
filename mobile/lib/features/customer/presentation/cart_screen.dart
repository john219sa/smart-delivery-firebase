import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/application/cart_controller.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _coupon = TextEditingController();
  bool _applying = false;

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final code = _coupon.text.trim();
    final cart = ref.read(cartProvider);
    if (code.isEmpty || cart.isEmpty) return;

    setState(() => _applying = true);
    try {
      final discount = await ref.read(customerRepositoryProvider).validateCoupon(
            code: code,
            restaurantId: cart.restaurant!.id,
            subtotal: cart.subtotal,
          );
      ref.read(cartProvider.notifier).applyCoupon(code.toUpperCase(), discount);
      if (mounted) showSnack(context, 'تم تطبيق الكوبون 🎉');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('سلتي', style: AppText.title(20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: cart.isEmpty
          ? EmptyView(
              icon: Icons.shopping_bag_outlined,
              title: 'سلتك فاضية',
              subtitle: 'ضيف وجبات من مطعمك المفضل',
              action: SizedBox(
                width: 220,
                child: PrimaryButton(label: 'تصفح المطاعم', onPressed: () => context.go('/customer/home')),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.storefront_rounded, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Text(cartRestaurantName(cart), style: AppText.title(17)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final line in cart.lines) _CartLineTile(line: line),
                const SizedBox(height: 4),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('كوبون خصم', style: AppText.title(16)),
                      const SizedBox(height: 10),
                      if (cart.couponCode != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.success.withAlpha(25),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_offer_rounded, color: AppColors.success),
                              const SizedBox(width: 8),
                              Text('${cart.couponCode} · خصم ${egp(cart.discount)}',
                                  style: AppText.body(14, color: AppColors.text, weight: FontWeight.w800)),
                            ],
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _coupon,
                                textCapitalization: TextCapitalization.characters,
                                cursorColor: AppColors.primary,
                                decoration: InputDecoration(
                                  hintText: 'اكتب الكود',
                                  filled: true,
                                  fillColor: const Color(0xFFFFFCF8),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: const BorderSide(color: Color(0xFFE8D9C8)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: const BorderSide(color: Color(0xFFE8D9C8)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: _applying ? null : _applyCoupon,
                              child: Container(
                                height: 50,
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.text,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: _applying
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                      )
                                    : Text('تطبيق', style: AppText.title(14, color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    children: [
                      PriceRow('المجموع', egp(cart.subtotal)),
                      PriceRow('رسوم التوصيل', cart.deliveryFee == 0 ? 'مجاني' : egp(cart.deliveryFee)),
                      if (cart.discount > 0)
                        PriceRow('الخصم', '- ${egp(cart.discount)}', color: AppColors.success),
                      const Divider(height: 22, color: AppColors.border),
                      PriceRow('الإجمالي', egp(cart.total), bold: true, color: AppColors.primaryDark),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'المتابعة للدفع',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => context.push('/customer/checkout'),
                ),
              ],
            ),
    );
  }
}

class _CartLineTile extends ConsumerWidget {
  const _CartLineTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider.notifier);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.item.name, style: AppText.title(16)),
                  if (line.extras.isNotEmpty)
                    Text(line.extras.map((e) => e.name).join('، '), style: AppText.body(12.5)),
                  const SizedBox(height: 6),
                  Text(egp(line.total), style: AppText.title(15, color: AppColors.primaryDark)),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFFCF8),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      line.quantity == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
                      color: line.quantity == 1 ? AppColors.error : AppColors.text,
                    ),
                    onPressed: () => notifier.setQuantity(line.key, line.quantity - 1),
                  ),
                  Text('${line.quantity}', style: AppText.title(16)),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.add_rounded, color: AppColors.primary),
                    onPressed: () => notifier.setQuantity(line.key, line.quantity + 1),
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