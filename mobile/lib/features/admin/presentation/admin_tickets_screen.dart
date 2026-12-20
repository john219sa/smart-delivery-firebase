import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/admin/application/admin_providers.dart';
import 'package:smart_delivery/features/admin/data/admin_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

String _statusLabel(String s) => switch (s) {
      'OPEN' => 'مفتوحة',
      'IN_PROGRESS' => 'قيد المعالجة',
      'CLOSED' => 'مغلقة',
      _ => s,
    };

Color _statusColor(String s) => switch (s) {
      'OPEN' => AppColors.error,
      'IN_PROGRESS' => AppColors.warning,
      _ => AppColors.success,
    };

class AdminTicketsScreen extends ConsumerWidget {
  const AdminTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(ticketsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('تذاكر الدعم', style: AppText.title(20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => ref.invalidate(ticketsProvider),
        child: tickets.when(
          loading: () => const LoadingView(),
          error: (e, _) => ListView(children: [ErrorView(error: e, onRetry: () => ref.invalidate(ticketsProvider))]),
          data: (list) => list.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 60),
                    EmptyView(
                      icon: Icons.support_agent_rounded,
                      title: 'مفيش تذاكر',
                      subtitle: 'مشاكل المستخدمين هتظهر هنا',
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final t = list[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        onTap: () => showAppSheet<void>(context, _TicketSheet(ticket: t)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(t.subject, style: AppText.title(16))),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _statusColor(t.status).withAlpha(30),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _statusLabel(t.status),
                                    style: AppText.body(12, color: _statusColor(t.status), weight: FontWeight.w900),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${t.userName} (${roleSingular(t.userRole)}) · ${formatDate(t.createdAt)}',
                                style: AppText.body(12.5)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _TicketSheet extends ConsumerWidget {
  const _TicketSheet({required this.ticket});

  final TicketModel ticket;

  Future<void> _set(BuildContext context, WidgetRef ref, String status) async {
    try {
      await ref.read(adminRepositoryProvider).setTicketStatus(ticket.id, status);
      ref.invalidate(ticketsProvider);
      if (context.mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(ticket.subject, style: AppText.title(21)),
        const SizedBox(height: 4),
        Text('${ticket.userName} · ${formatDate(ticket.createdAt)}', style: AppText.body(13)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(ticket.message, style: AppText.body(15, color: AppColors.text)),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            if (ticket.status != 'IN_PROGRESS')
              Expanded(
                child: ActionButton(
                  label: 'قيد المعالجة',
                  outlined: true,
                  color: AppColors.warning,
                  onTap: () => _set(context, ref, 'IN_PROGRESS'),
                ),
              ),
            if (ticket.status != 'IN_PROGRESS' && ticket.status != 'CLOSED') const SizedBox(width: 10),
            if (ticket.status != 'CLOSED')
              Expanded(
                child: ActionButton(label: 'إغلاق التذكرة', onTap: () => _set(context, ref, 'CLOSED')),
              ),
          ],
        ),
      ],
    );
  }
}