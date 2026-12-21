import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

// Decides what a restaurant account sees: apply, wait for approval, or the app
class RestaurantGate extends ConsumerStatefulWidget {
  const RestaurantGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RestaurantGate> createState() => _RestaurantGateState();
}

class _RestaurantGateState extends ConsumerState<RestaurantGate> {
  Timer? _timer;
  bool _reapply = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      final list = ref.read(myRestaurantsProvider).value;
      if (list != null && list.isNotEmpty && firstApproved(list) == null) {
        ref.invalidate(myRestaurantsProvider);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(myRestaurantsProvider);

    return async.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(
        body: ErrorView(error: e, onRetry: () => ref.invalidate(myRestaurantsProvider)),
      ),
      data: (list) {
        if (firstApproved(list) != null) return widget.child;
        if (list.isEmpty || _reapply) {
          return RestaurantApplyScreen(onDone: () => setState(() => _reapply = false));
        }
        return PendingApprovalView(
          rejected: list.every((r) => r.approvalStatus == 'REJECTED'),
          onRefresh: () => ref.invalidate(myRestaurantsProvider),
          onReapply: () => setState(() => _reapply = true),
        );
      },
    );
  }
}

class RestaurantApplyScreen extends ConsumerStatefulWidget {
  const RestaurantApplyScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<RestaurantApplyScreen> createState() => _RestaurantApplyScreenState();
}

class _RestaurantApplyScreenState extends ConsumerState<RestaurantApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _fee = TextEditingController(text: '15');
  String? _categoryId;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _fee.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      showSnack(context, 'اختار تصنيف المطعم');
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(partnerRepositoryProvider).applyRestaurant(
            categoryId: _categoryId!,
            name: _name.text.trim(),
            description: _description.text.trim(),
            deliveryFee: double.tryParse(_fee.text.trim()) ?? 0,
          );
      ref.invalidate(myRestaurantsProvider);
      widget.onDone();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('سجّل مطعمك', style: AppText.title(28)),
                const SizedBox(height: 4),
                Text('بيانات مطعمك هتتراجع من الإدارة قبل التفعيل', style: AppText.body(14)),
                const SizedBox(height: 22),
                AppTextField(
                  controller: _name,
                  label: 'اسم المطعم',
                  icon: Icons.storefront_outlined,
                  validator: (v) => (v == null || v.trim().length < 2) ? 'اكتب اسم المطعم' : null,
                ),
                const SizedBox(height: 12),
                AppTextField(controller: _description, label: 'وصف مختصر (اختياري)', icon: Icons.notes_rounded),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _fee,
                  label: 'رسوم التوصيل (ج.م)',
                  icon: Icons.delivery_dining_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                Text('التصنيف', style: AppText.title(17)),
                const SizedBox(height: 10),
                categories.when(
                  loading: () => const LoadingView(),
                  error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(categoriesProvider)),
                  data: (list) => Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final c in list)
                        GestureDetector(
                          onTap: () => setState(() => _categoryId = c.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: _categoryId == c.id ? AppColors.primary : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _categoryId == c.id ? AppColors.primary : AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  categoryIcon(c.nameEn),
                                  size: 18,
                                  color: _categoryId == c.id ? Colors.white : AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  c.nameAr,
                                  style: AppText.body(
                                    14,
                                    color: _categoryId == c.id ? Colors.white : AppColors.text,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(label: 'إرسال الطلب', onPressed: _submit, loading: _loading),
                TextButton(
                  onPressed: () => ref.read(partnerRepositoryProvider).toString().isEmpty ? null : null,
                  child: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}