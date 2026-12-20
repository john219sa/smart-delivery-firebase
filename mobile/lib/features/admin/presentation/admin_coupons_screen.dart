import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/admin/application/admin_providers.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class AdminCouponsScreen extends ConsumerWidget {
  const AdminCouponsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coupons = ref.watch(couponsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('الكوبونات', style: AppText.title(20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => context.pop(),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: 'كوبون جديد',
            icon: Icons.add_rounded,
            onPressed: () => showAppSheet<void>(context, const _CouponSheet()),
          ),
        ),
      ),
      body: coupons.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(couponsProvider)),
        data: (list) => list.isEmpty
            ? const EmptyView(icon: Icons.local_offer_rounded, title: 'مفيش كوبونات')
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final c = list[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: c.isActive ? const LinearGradient(colors: AppGradients.button) : null,
                              color: c.isActive ? null : AppColors.textMuted.withAlpha(90),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(c.code, style: AppText.title(14, color: Colors.white)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.discountLabel, style: AppText.title(15.5)),
                                Text(
                                  c.minOrder > 0 ? 'أقل طلب ${egp(c.minOrder)}' : 'من غير حد أدنى',
                                  style: AppText.body(12.5),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: c.isActive,
                            activeTrackColor: AppColors.success,
                            inactiveTrackColor: const Color(0xFFE5D9CC),
                            onChanged: (v) async {
                              try {
                                await ref.read(adminRepositoryProvider).setCouponActive(c.id, v);
                                ref.invalidate(couponsProvider);
                              } on ApiException catch (e) {
                                if (context.mounted) showSnack(context, e.message);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _CouponSheet extends ConsumerStatefulWidget {
  const _CouponSheet();

  @override
  ConsumerState<_CouponSheet> createState() => _CouponSheetState();
}

class _CouponSheetState extends ConsumerState<_CouponSheet> {
  final _code = TextEditingController();
  final _value = TextEditingController();
  final _min = TextEditingController(text: '0');
  String _type = 'PERCENT';
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    _min.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = double.tryParse(_value.text.trim());
    if (_code.text.trim().length < 3 || value == null || value <= 0) {
      showSnack(context, 'اكتب كود (3 حروف على الأقل) وقيمة الخصم');
      return;
    }
    if (_type == 'PERCENT' && value > 100) {
      showSnack(context, 'النسبة مينفعش تزيد عن 100%');
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(adminRepositoryProvider).createCoupon(
            code: _code.text.trim(),
            discountType: _type,
            discountValue: value,
            minOrder: double.tryParse(_min.text.trim()) ?? 0,
          );
      ref.invalidate(couponsProvider);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.code == 'ALREADY_EXISTS' ? 'الكود ده موجود قبل كده' : e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('كوبون جديد', style: AppText.title(21)),
        const SizedBox(height: 14),
        AppTextField(controller: _code, label: 'كود الخصم (مثال: RAMADAN20)', icon: Icons.confirmation_number_outlined),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final t in const [('PERCENT', 'نسبة %'), ('FIXED', 'مبلغ ثابت')])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _type = t.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: _type == t.$1 ? const LinearGradient(colors: AppGradients.button) : null,
                        color: _type == t.$1 ? null : const Color(0xFFFFFCF8),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _type == t.$1 ? Colors.transparent : AppColors.border),
                      ),
                      child: Text(
                        t.$2,
                        style: AppText.title(14.5, color: _type == t.$1 ? Colors.white : AppColors.text),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _value,
          label: _type == 'PERCENT' ? 'نسبة الخصم (%)' : 'قيمة الخصم (ج.م)',
          icon: Icons.percent_rounded,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _min,
          label: 'أقل قيمة للطلب (ج.م)',
          icon: Icons.shopping_bag_outlined,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 18),
        PrimaryButton(label: 'إنشاء الكوبون', onPressed: _save, loading: _loading),
      ],
    );
  }
}