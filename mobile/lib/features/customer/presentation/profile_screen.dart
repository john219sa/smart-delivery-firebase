import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/customer/application/cart_controller.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final wallet = ref.watch(walletProvider);
    final addresses = ref.watch(addressesProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text('حسابي', style: AppText.title(26)),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: AppGradients.button),
                  ),
                  child: Text(
                    userInitial(user?.fullName ?? ''),
                    style: AppText.title(28, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.fullName ?? '', style: AppText.title(18)),
                      Text(user?.email ?? '', style: AppText.body(13)),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(user?.phone ?? '', style: AppText.body(13)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          wallet.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              error: e,
              onRetry: () => ref.invalidate(walletProvider),
            ),
            data: (w) => Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF3A2218), Color(0xFFFF6B2C)],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(80),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'محفظتي',
                        style: AppText.body(
                          15,
                          color: Colors.white,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(egp(w.balance), style: AppText.display(42)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        color: Color(0xFFFFD27A),
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${w.loyaltyPoints} نقطة ولاء',
                        style: AppText.body(
                          14,
                          color: Colors.white,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _WalletButton(
                          icon: Icons.add_card_rounded,
                          label: 'شحن الرصيد',
                          onTap: () =>
                              showAppSheet<void>(context, const _TopupSheet()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _WalletButton(
                          icon: Icons.swap_horiz_rounded,
                          label: 'تحويل النقاط',
                          onTap: () async {
                            final points = (w.loyaltyPoints ~/ 10) * 10;
                            if (points < 10) {
                              showSnack(context, 'محتاج 10 نقاط على الأقل');
                              return;
                            }
                            try {
                              await ref
                                  .read(customerRepositoryProvider)
                                  .redeemPoints(points);
                              ref.invalidate(walletProvider);
                              if (context.mounted) {
                                showSnack(
                                  context,
                                  'تم تحويل $points نقطة لرصيد ${egp(points / 10)}',
                                );
                              }
                            } on ApiException catch (e) {
                              if (context.mounted)
                                showSnack(context, e.message);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => context.push('/customer/addresses'),
            child: AppCard(
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('عناويني', style: AppText.title(16)),
                        Text(
                          addresses.when(
                            data: (a) => a.isEmpty
                                ? 'لسه مضفتش عنوان'
                                : a.map((e) => e.label).join('، '),
                            loading: () => '...',
                            error: (e, _) => '',
                          ),
                          style: AppText.body(13),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('كود الدعوة', style: AppText.title(16)),
                      Text('شارك كودك مع صحابك', style: AppText.body(13)),
                    ],
                  ),
                ),
                Text(
                  user?.referralCode ?? '',
                  style: AppText.title(16, color: AppColors.primaryDark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: () {
              ref.read(cartProvider.notifier).clear();
              ref.read(authControllerProvider.notifier).logout();
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(27),
              ),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}

class _WalletButton extends StatelessWidget {
  const _WalletButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(36),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withAlpha(90)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.body(
                13.5,
                color: Colors.white,
                weight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopupSheet extends ConsumerStatefulWidget {
  const _TopupSheet();

  @override
  ConsumerState<_TopupSheet> createState() => _TopupSheetState();
}

class _TopupSheetState extends ConsumerState<_TopupSheet> {
  double _amount = 200;
  bool _loading = false;

  Future<void> _topup() async {
    setState(() => _loading = true);
    try {
      await ref.read(customerRepositoryProvider).topup(_amount);
      ref.invalidate(walletProvider);
      if (mounted) {
        showSnack(context, 'تم شحن ${egp(_amount)} (تجريبي)');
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
        Text('شحن المحفظة', style: AppText.title(21)),
        const SizedBox(height: 4),
        Text('شحن تجريبي لحد ما نربط بوابة الدفع', style: AppText.body(13)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final a in const [100.0, 200.0, 500.0, 1000.0])
              GestureDetector(
                onTap: () => setState(() => _amount = a),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: _amount == a
                        ? const LinearGradient(colors: AppGradients.button)
                        : null,
                    color: _amount == a ? null : const Color(0xFFFFFCF8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _amount == a
                          ? Colors.transparent
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    egp(a),
                    style: AppText.title(
                      15,
                      color: _amount == a ? Colors.white : AppColors.text,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'شحن ${egp(_amount)}',
          onPressed: _topup,
          loading: _loading,
        ),
      ],
    );
  }
}
