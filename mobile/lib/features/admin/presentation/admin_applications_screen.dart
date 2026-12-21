import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/admin/application/admin_providers.dart';
import 'package:smart_delivery/features/admin/data/admin_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

class AdminApplicationsScreen extends ConsumerStatefulWidget {
  const AdminApplicationsScreen({super.key});

  @override
  ConsumerState<AdminApplicationsScreen> createState() => _AdminApplicationsScreenState();
}

class _AdminApplicationsScreenState extends ConsumerState<AdminApplicationsScreen> {
  int _tab = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      ref.invalidate(pendingRestaurantsProvider);
      ref.invalidate(pendingDriversProvider);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _decide(String type, String id, String status, String name) async {
    if (status == 'REJECTED') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('رفض الطلب؟'),
          content: Text('هيتم رفض طلب "$name" وهيتبلّغ بالقرار.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('رجوع')),
            FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('رفض')),
          ],
        ),
      );
      if (ok != true) return;
    }

    try {
      await ref.read(adminRepositoryProvider).decide(type, id, status);
      ref.invalidate(pendingRestaurantsProvider);
      ref.invalidate(pendingDriversProvider);
      ref.invalidate(adminStatsProvider);
      if (mounted) showSnack(context, status == 'APPROVED' ? 'تمت الموافقة على $name ✅' : 'تم رفض الطلب');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final restaurants = ref.watch(pendingRestaurantsProvider);
    final drivers = ref.watch(pendingDriversProvider);
    final rCount = restaurants.value?.length ?? 0;
    final dCount = drivers.value?.length ?? 0;

    Widget tab(int i, String label, int count) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _tab == i ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _tab == i ? AppColors.text : AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label,
                        style: AppText.body(14, color: _tab == i ? Colors.white : AppColors.text, weight: FontWeight.w800)),
                    if (count > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                        child: Text('$count', style: AppText.body(12, color: Colors.white, weight: FontWeight.w900)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text('الموافقات', style: AppText.title(26)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(children: [tab(0, 'المطاعم', rCount), tab(1, 'السائقين', dCount)]),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                ref.invalidate(pendingRestaurantsProvider);
                ref.invalidate(pendingDriversProvider);
              },
              child: _tab == 0
                  ? restaurants.when(
                      loading: () => const LoadingView(),
                      error: (e, _) => ListView(
                        children: [ErrorView(error: e, onRetry: () => ref.invalidate(pendingRestaurantsProvider))],
                      ),
                      data: (list) => list.isEmpty
                          ? ListView(children: const [SizedBox(height: 60), _AllDone()])
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: list.length,
                              itemBuilder: (context, i) => _RestaurantApplication(
                                data: list[i],
                                onDecide: (s) => _decide('restaurant', list[i].id, s, list[i].name),
                              ),
                            ),
                    )
                  : drivers.when(
                      loading: () => const LoadingView(),
                      error: (e, _) => ListView(
                        children: [ErrorView(error: e, onRetry: () => ref.invalidate(pendingDriversProvider))],
                      ),
                      data: (list) => list.isEmpty
                          ? ListView(children: const [SizedBox(height: 60), _AllDone()])
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: list.length,
                              itemBuilder: (context, i) => _DriverApplication(
                                data: list[i],
                                onDecide: (s) => _decide('driver', list[i].id, s, list[i].name),
                              ),
                            ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllDone extends StatelessWidget {
  const _AllDone();

  @override
  Widget build(BuildContext context) => const EmptyView(
        icon: Icons.task_alt_rounded,
        title: 'مفيش طلبات منتظرة',
        subtitle: 'كل طلبات الانضمام اتراجعت 👏',
      );
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.text, {this.ltr = false});

  final IconData icon;
  final String text;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final t = Text(text, style: AppText.body(13.5, color: AppColors.text, weight: FontWeight.w600));
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(child: ltr ? Directionality(textDirection: TextDirection.ltr, child: t) : t),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.onDecide});

  final void Function(String status) onDecide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Expanded(
            child: ActionButton(
              label: 'رفض',
              outlined: true,
              color: AppColors.error,
              onTap: () => onDecide('REJECTED'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: ActionButton(label: 'موافقة', onTap: () => onDecide('APPROVED'))),
        ],
      ),
    );
  }
}

class _RestaurantApplication extends StatelessWidget {
  const _RestaurantApplication({required this.data, required this.onDecide});

  final PendingRestaurant data;
  final void Function(String status) onDecide;

  @override
  Widget build(BuildContext context) {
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
                Expanded(child: Text(data.name, style: AppText.title(18))),
                if (data.categoryAr != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(data.categoryAr!,
                        style: AppText.body(12, color: AppColors.primaryDark, weight: FontWeight.w800)),
                  ),
              ],
            ),
            if ((data.description ?? '').isNotEmpty) _Info(Icons.notes_rounded, data.description!),
            _Info(Icons.person_rounded, data.ownerName),
            _Info(Icons.mail_outline_rounded, data.ownerEmail, ltr: true),
            if (data.ownerPhone != null) _Info(Icons.phone_outlined, data.ownerPhone!, ltr: true),
            _Info(Icons.delivery_dining_rounded, 'رسوم التوصيل ${egp(data.deliveryFee)}'),
            _Actions(onDecide: onDecide),
          ],
        ),
      ),
    );
  }
}

class _DriverApplication extends StatelessWidget {
  const _DriverApplication({required this.data, required this.onDecide});

  final PendingDriver data;
  final void Function(String status) onDecide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.two_wheeler_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(data.name, style: AppText.title(18))),
              ],
            ),
            _Info(Icons.mail_outline_rounded, data.email, ltr: true),
            if (data.phone != null) _Info(Icons.phone_outlined, data.phone!, ltr: true),
            _Info(Icons.directions_bike_rounded, '${data.vehicleType} · ${data.plateNumber}'),
            _Info(Icons.badge_outlined, 'رخصة: ${data.license}'),
            _Info(Icons.credit_card_outlined, 'الرقم القومي: ${data.nationalId}'),
            _Actions(onDecide: onDecide),
          ],
        ),
      ),
    );
  }
}