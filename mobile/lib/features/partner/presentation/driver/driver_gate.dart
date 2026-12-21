import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

// Decides what a driver account sees: apply, wait for approval, or the app
class DriverGate extends ConsumerStatefulWidget {
  const DriverGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DriverGate> createState() => _DriverGateState();
}

class _DriverGateState extends ConsumerState<DriverGate> {
  Timer? _timer;
  bool _reapply = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      final profile = ref.read(driverProfileProvider).value;
      if (profile != null && profile.approvalStatus == 'PENDING') {
        ref.invalidate(driverProfileProvider);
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
    final async = ref.watch(driverProfileProvider);

    return async.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(
        body: ErrorView(error: e, onRetry: () => ref.invalidate(driverProfileProvider)),
      ),
      data: (profile) {
        if (profile != null && profile.approvalStatus == 'APPROVED') return widget.child;
        if (profile == null || _reapply) {
          return DriverApplyScreen(onDone: () => setState(() => _reapply = false));
        }
        return PendingApprovalView(
          rejected: profile.approvalStatus == 'REJECTED',
          onRefresh: () => ref.invalidate(driverProfileProvider),
          onReapply: () => setState(() => _reapply = true),
        );
      },
    );
  }
}

class DriverApplyScreen extends ConsumerStatefulWidget {
  const DriverApplyScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<DriverApplyScreen> createState() => _DriverApplyScreenState();
}

class _DriverApplyScreenState extends ConsumerState<DriverApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plate = TextEditingController();
  final _license = TextEditingController();
  final _nationalId = TextEditingController();
  String _vehicle = 'موتوسيكل';
  bool _loading = false;

  @override
  void dispose() {
    _plate.dispose();
    _license.dispose();
    _nationalId.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(partnerRepositoryProvider).applyDriver(
            vehicleType: _vehicle,
            plateNumber: _plate.text.trim(),
            licenseNumber: _license.text.trim(),
            nationalId: _nationalId.text.trim(),
          );
      ref.invalidate(driverProfileProvider);
      widget.onDone();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _required(String? v) => (v == null || v.trim().length < 2) ? 'الحقل ده مطلوب' : null;

  @override
  Widget build(BuildContext context) {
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
                Text('انضم كسائق', style: AppText.title(28)),
                const SizedBox(height: 4),
                Text('بياناتك هتتراجع من الإدارة قبل التفعيل', style: AppText.body(14)),
                const SizedBox(height: 22),
                Text('نوع المركبة', style: AppText.title(17)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final v in const [
                      ('موتوسيكل', Icons.two_wheeler_rounded),
                      ('عجلة', Icons.pedal_bike_rounded),
                      ('سيارة', Icons.directions_car_rounded),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GestureDetector(
                            onTap: () => setState(() => _vehicle = v.$1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: _vehicle == v.$1 ? AppColors.primary : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _vehicle == v.$1 ? AppColors.primary : AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  Icon(v.$2, color: _vehicle == v.$1 ? Colors.white : AppColors.primary),
                                  const SizedBox(height: 4),
                                  Text(
                                    v.$1,
                                    style: AppText.body(
                                      13,
                                      color: _vehicle == v.$1 ? Colors.white : AppColors.text,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                AppTextField(
                  controller: _plate,
                  label: 'رقم اللوحة',
                  icon: Icons.pin_outlined,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _license,
                  label: 'رقم رخصة القيادة',
                  icon: Icons.badge_outlined,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _nationalId,
                  label: 'الرقم القومي',
                  icon: Icons.credit_card_outlined,
                  keyboardType: TextInputType.number,
                  validator: _required,
                ),
                const SizedBox(height: 26),
                PrimaryButton(label: 'إرسال الطلب', onPressed: _submit, loading: _loading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}