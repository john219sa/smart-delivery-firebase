import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/application/cart_controller.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _notes = TextEditingController();
  String? _addressId;
  String _payment = 'CASH';
  bool _loading = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _openAddAddress() async {
    final created = await showAppSheet<AddressModel>(
      context,
      const _AddAddressSheet(),
    );
    if (created != null) {
      ref.invalidate(addressesProvider);
      setState(() => _addressId = created.id);
    }
  }

  Future<void> _placeOrder(String addressId) async {
    final cart = ref.read(cartProvider);
    setState(() => _loading = true);
    try {
      final id = await ref
          .read(customerRepositoryProvider)
          .createOrder(
            restaurantId: cart.restaurant!.id,
            addressId: addressId,
            paymentMethod: _payment,
            lines: cart.lines,
            couponCode: cart.couponCode,
            notes: _notes.text.trim(),
          );
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(ordersProvider);
      ref.invalidate(walletProvider);
      if (mounted) context.go('/customer/order/$id');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final addresses = ref.watch(addressesProvider);
    final wallet = ref.watch(walletProvider);

    final list = addresses.value ?? const <AddressModel>[];
    final effectiveId =
        _addressId ??
        (list.isEmpty
            ? null
            : list.firstWhere((a) => a.isDefault, orElse: () => list.first).id);
    final balance = wallet.value?.balance ?? 0;
    final walletEnough = balance >= cart.total;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('إتمام الطلب', style: AppText.title(20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: cart.isEmpty
          ? const EmptyView(
              icon: Icons.shopping_bag_outlined,
              title: 'سلتك فاضية',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Text('عنوان التوصيل', style: AppText.title(18)),
                const SizedBox(height: 10),
                addresses.when(
                  loading: () => const LoadingView(),
                  error: (e, _) => ErrorView(
                    error: e,
                    onRetry: () => ref.invalidate(addressesProvider),
                  ),
                  data: (items) => Column(
                    children: [
                      for (final a in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ChoiceCard(
                            selected: a.id == effectiveId,
                            icon: Icons.location_on_rounded,
                            title: a.label,
                            subtitle: a.street,
                            onTap: () => setState(() => _addressId = a.id),
                          ),
                        ),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            'لسه مضفتش عنوان توصيل، اضغط على "إضافة عنوان جديد" عشان تكمل',
                            style: AppText.body(
                              13.5,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      GestureDetector(
                        onTap: _openAddAddress,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_location_alt_rounded,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'إضافة عنوان جديد',
                                style: AppText.title(
                                  15,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text('طريقة الدفع', style: AppText.title(18)),
                const SizedBox(height: 10),
                _ChoiceCard(
                  selected: _payment == 'CASH',
                  icon: Icons.payments_rounded,
                  title: 'كاش عند الاستلام',
                  subtitle: 'ادفع للسائق لما يوصلك',
                  onTap: () => setState(() => _payment = 'CASH'),
                ),
                const SizedBox(height: 10),
                _ChoiceCard(
                  selected: _payment == 'WALLET',
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'من المحفظة',
                  subtitle:
                      'رصيدك ${egp(balance)}${walletEnough ? '' : ' (غير كافي)'}',
                  enabled: walletEnough,
                  onTap: () => setState(() => _payment = 'WALLET'),
                ),
                const SizedBox(height: 22),
                Text('ملاحظات للمطعم', style: AppText.title(18)),
                const SizedBox(height: 10),
                AppTextField(
                  controller: _notes,
                  label: 'مثال: من غير بصل',
                  icon: Icons.sticky_note_2_outlined,
                ),
                const SizedBox(height: 22),
                AppCard(
                  child: Column(
                    children: [
                      PriceRow('المجموع', egp(cart.subtotal)),
                      PriceRow(
                        'رسوم التوصيل',
                        cart.deliveryFee == 0 ? 'مجاني' : egp(cart.deliveryFee),
                      ),
                      if (cart.discount > 0)
                        PriceRow(
                          'الخصم',
                          '- ${egp(cart.discount)}',
                          color: AppColors.success,
                        ),
                      const Divider(height: 22, color: AppColors.border),
                      PriceRow(
                        'الإجمالي',
                        egp(cart.total),
                        bold: true,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'تأكيد الطلب · ${egp(cart.total)}',
                  loading: _loading,
                  onPressed: (_payment == 'WALLET' && !walletEnough)
                      ? null
                      : () {
                          if (effectiveId == null) {
                            showSnack(context, 'اختار عنوان التوصيل الأول');
                            _openAddAddress();
                            return;
                          }
                          _placeOrder(effectiveId);
                        },
                ),
              ],
            ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary.withAlpha(18) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(selected ? 40 : 22),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.title(15.5)),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(13),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.primary : AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddAddressSheet extends ConsumerStatefulWidget {
  const _AddAddressSheet();

  @override
  ConsumerState<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<_AddAddressSheet> {
  final _label = TextEditingController(text: 'البيت');
  final _street = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _label.dispose();
    _street.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_label.text.trim().isEmpty || _street.text.trim().length < 3) {
      showSnack(context, 'اكتب اسم العنوان وتفاصيله');
      return;
    }
    setState(() => _loading = true);
    try {
      // Map pin selection is added later; for now a default Alexandria location is used
      final created = await ref
          .read(customerRepositoryProvider)
          .addAddress(
            label: _label.text.trim(),
            street: _street.text.trim(),
            lat: 31.2001,
            lng: 29.9187,
            isDefault: (ref.read(addressesProvider).value ?? const []).isEmpty,
          );
      if (mounted) Navigator.of(context).pop(created);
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
        Text('عنوان جديد', style: AppText.title(21)),
        const SizedBox(height: 14),
        AppTextField(
          controller: _label,
          label: 'اسم العنوان (البيت، الشغل...)',
          icon: Icons.label_outline_rounded,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _street,
          label: 'الشارع والمنطقة',
          icon: Icons.location_on_outlined,
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'حفظ العنوان',
          onPressed: _save,
          loading: _loading,
        ),
      ],
    );
  }
}
