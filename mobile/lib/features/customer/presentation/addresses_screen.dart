import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/application/address_providers.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/customer/presentation/add_address_sheet.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      ref.invalidate(addressesProvider);
    } catch (_) {
      if (context.mounted) showSnack(context, 'حصلت مشكلة، جرب تاني');
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AddressModel a,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('حذف العنوان', style: AppText.title(18)),
        content: Text('هتحذف عنوان "${a.label}"؟', style: AppText.body(14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('حذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await _run(
        context,
        ref,
        () => ref.read(addressesRepositoryProvider).delete(a.id),
      );
    }
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    AddressModel a,
  ) async {
    final saved = await showAppSheet<bool>(
      context,
      _EditAddressSheet(address: a),
    );
    if (saved == true) ref.invalidate(addressesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          final created = await showAppSheet<AddressModel>(
            context,
            const AddAddressSheet(),
          );
          if (created != null) ref.invalidate(addressesProvider);
        },
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('عنوان جديد'),
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('عناويني', style: AppText.title(20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: addresses.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(addressesProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyView(
              icon: Icons.location_off_outlined,
              title: 'لسه مضفتش عنوان',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final a = items[i];
              return AppCard(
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
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  a.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.title(16),
                                ),
                              ),
                              if (a.isDefault) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withAlpha(25),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'افتراضي',
                                    style: AppText.body(
                                      11.5,
                                      color: AppColors.primaryDark,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            a.street,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(13),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: AppColors.textMuted,
                      ),
                      onSelected: (v) {
                        switch (v) {
                          case 'default':
                            _run(
                              context,
                              ref,
                              () => ref
                                  .read(addressesRepositoryProvider)
                                  .setDefault(a.id),
                            );
                          case 'edit':
                            _edit(context, ref, a);
                          case 'delete':
                            _confirmDelete(context, ref, a);
                        }
                      },
                      itemBuilder: (_) => [
                        if (!a.isDefault)
                          const PopupMenuItem(
                            value: 'default',
                            child: Text('تعيين كافتراضي'),
                          ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('تعديل'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('حذف'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EditAddressSheet extends ConsumerStatefulWidget {
  const _EditAddressSheet({required this.address});

  final AddressModel address;

  @override
  ConsumerState<_EditAddressSheet> createState() => _EditAddressSheetState();
}

class _EditAddressSheetState extends ConsumerState<_EditAddressSheet> {
  late final _label = TextEditingController(text: widget.address.label);
  late final _street = TextEditingController(text: widget.address.street);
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
      await ref
          .read(addressesRepositoryProvider)
          .update(
            widget.address.id,
            label: _label.text.trim(),
            street: _street.text.trim(),
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) showSnack(context, 'حصلت مشكلة، جرب تاني');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('تعديل العنوان', style: AppText.title(21)),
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
        PrimaryButton(label: 'حفظ', onPressed: _save, loading: _loading),
      ],
    );
  }
}
