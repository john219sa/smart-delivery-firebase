import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.outlined = false,
    this.color,
  });

  final String label;
  final VoidCallback onTap;
  final bool outlined;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: outlined
              ? null
              : (color == null
                  ? const LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: AppGradients.button,
                    )
                  : LinearGradient(colors: [c, c])),
          borderRadius: BorderRadius.circular(23),
          border: outlined ? Border.all(color: c, width: 1.5) : null,
        ),
        child: Text(label, style: AppText.title(14.5, color: outlined ? c : Colors.white)),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.icon, required this.label, required this.value, this.color});

  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.withAlpha(28), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: c, size: 22),
          ),
          const SizedBox(height: 10),
          Text(value, style: AppText.title(20)),
          Text(label, style: AppText.body(12.5)),
        ],
      ),
    );
  }
}

class SwitchCard extends StatelessWidget {
  const SwitchCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: value
            ? const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: AppGradients.sunrise,
              )
            : null,
        color: value ? null : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: value ? Colors.transparent : AppColors.border),
        boxShadow: [
          BoxShadow(
            color: (value ? AppColors.primary : const Color(0xFF8A5A2B)).withAlpha(value ? 90 : 24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: value ? Colors.white.withAlpha(55) : AppColors.primary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: value ? Colors.white : AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title(16.5, color: value ? Colors.white : AppColors.text)),
                Text(subtitle, style: AppText.body(13, color: value ? Colors.white70 : AppColors.textMuted)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primaryDark,
            inactiveTrackColor: const Color(0xFFE5D9CC),
          ),
        ],
      ),
    );
  }
}

class WithdrawSheet extends ConsumerStatefulWidget {
  const WithdrawSheet({super.key, required this.balance});

  final double balance;

  @override
  ConsumerState<WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends ConsumerState<WithdrawSheet> {
  final _amount = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount < 50) {
      showSnack(context, 'أقل مبلغ للسحب 50 ج.م');
      return;
    }
    if (amount > widget.balance) {
      showSnack(context, 'المبلغ أكبر من رصيدك');
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(partnerRepositoryProvider).withdraw(amount);
      ref.invalidate(walletProvider);
      ref.invalidate(earningsProvider);
      if (mounted) {
        showSnack(context, 'تم تسجيل طلب سحب ${egp(amount)}');
        Navigator.of(context).pop();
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
        Text('سحب الأرباح', style: AppText.title(21)),
        const SizedBox(height: 4),
        Text('رصيدك المتاح ${egp(widget.balance)}', style: AppText.body(13.5)),
        const SizedBox(height: 14),
        AppTextField(
          controller: _amount,
          label: 'المبلغ (50 ج.م على الأقل)',
          icon: Icons.payments_outlined,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 18),
        PrimaryButton(label: 'تأكيد السحب', onPressed: _submit, loading: _loading),
      ],
    );
  }
}

// Shown to restaurants and drivers while the admin reviews their application
class PendingApprovalView extends ConsumerWidget {
  const PendingApprovalView({
    super.key,
    required this.rejected,
    required this.onRefresh,
    required this.onReapply,
  });

  final bool rejected;
  final VoidCallback onRefresh;
  final VoidCallback onReapply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = rejected ? AppColors.error : AppColors.primary;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(color: color.withAlpha(25), shape: BoxShape.circle),
                  child: Icon(
                    rejected ? Icons.cancel_rounded : Icons.hourglass_top_rounded,
                    size: 60,
                    color: color,
                  ),
                ),
                const SizedBox(height: 20),
                Text(rejected ? 'تم رفض الطلب' : 'طلبك قيد المراجعة', style: AppText.title(24)),
                const SizedBox(height: 8),
                Text(
                  rejected
                      ? 'تقدر تقدّم طلب جديد ببيانات صحيحة.'
                      : 'فريق الإدارة بيراجع بياناتك، وهتوصلك رسالة أول ما يتم التفعيل. الصفحة بتتحدث لوحدها.',
                  textAlign: TextAlign.center,
                  style: AppText.body(15),
                ),
                const SizedBox(height: 24),
                if (rejected)
                  PrimaryButton(label: 'تقديم طلب جديد', onPressed: onReapply)
                else
                  OutlinedButton.icon(
                    onPressed: onRefresh,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryDark,
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size(220, 52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('تحديث الحالة'),
                  ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                  child: Text('تسجيل الخروج', style: AppText.body(14, color: AppColors.error, weight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}