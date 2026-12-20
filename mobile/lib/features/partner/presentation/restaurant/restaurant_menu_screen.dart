import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';
import 'package:smart_delivery/features/partner/application/partner_providers.dart';
import 'package:smart_delivery/features/partner/presentation/partner_widgets.dart';

class RestaurantMenuScreen extends ConsumerWidget {
  const RestaurantMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurants = ref.watch(myRestaurantsProvider).value ?? const [];
    final r = firstApproved(restaurants);

    if (r == null) {
      return const EmptyView(icon: Icons.restaurant_menu_rounded, title: 'مفيش مطعم مفعّل');
    }

    final menu = ref.watch(menuProvider(r.id));

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(menuProvider(r.id));
          try {
            await ref.read(menuProvider(r.id).future);
          } catch (_) {}
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text('المنيو', style: AppText.title(26)),
            const SizedBox(height: 14),
            SwitchCard(
              icon: Icons.storefront_rounded,
              title: r.name,
              subtitle: r.isOpen ? 'مفتوح ويستقبل الطلبات' : 'مغلق حالياً',
              value: r.isOpen,
              onChanged: (v) async {
                try {
                  await ref.read(partnerRepositoryProvider).setOpen(r.id, v);
                  ref.invalidate(myRestaurantsProvider);
                } on ApiException catch (e) {
                  if (context.mounted) showSnack(context, e.message);
                }
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text('الأقسام والوجبات', style: AppText.title(18)),
                const Spacer(),
                GestureDetector(
                  onTap: () => showAppSheet<void>(context, _SectionSheet(restaurantId: r.id)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: AppGradients.button),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        const SizedBox(width: 4),
                        Text('قسم جديد', style: AppText.body(13, color: Colors.white, weight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            menu.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(menuProvider(r.id))),
              data: (sections) => sections.isEmpty
                  ? const EmptyView(
                      icon: Icons.menu_book_rounded,
                      title: 'المنيو فاضي',
                      subtitle: 'ابدأ بإضافة قسم (برجر، مشروبات...) وبعدين الوجبات',
                    )
                  : Column(
                      children: [
                        for (final s in sections) _SectionCard(restaurantId: r.id, section: s),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends ConsumerWidget {
  const _SectionCard({required this.restaurantId, required this.section});

  final String restaurantId;
  final MenuSectionModel section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(section.name, style: AppText.title(17))),
                TextButton.icon(
                  onPressed: () => showAppSheet<void>(
                    context,
                    _ItemSheet(restaurantId: restaurantId, sectionId: section.id),
                  ),
                  icon: const Icon(Icons.add_circle_rounded, size: 20),
                  label: const Text('وجبة'),
                ),
              ],
            ),
            if (section.items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('لسه مفيش وجبات في القسم ده', style: AppText.body(13)),
              ),
            for (final item in section.items) _ItemRow(restaurantId: restaurantId, section: section, item: item),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.restaurantId, required this.section, required this.item});

  final String restaurantId;
  final MenuSectionModel section;
  final MenuItemModel item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppSheet<void>(
                context,
                _ItemSheet(restaurantId: restaurantId, sectionId: section.id, item: item),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: AppText.body(15, color: item.isAvailable ? AppColors.text : AppColors.textMuted, weight: FontWeight.w800),
                  ),
                  Text(egp(item.price), style: AppText.body(13.5, color: AppColors.primaryDark, weight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          Switch(
            value: item.isAvailable,
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: const Color(0xFFE5D9CC),
            onChanged: (v) async {
              try {
                await ref.read(partnerRepositoryProvider).updateItem(item.id, {'isAvailable': v});
                ref.invalidate(menuProvider(restaurantId));
              } on ApiException catch (e) {
                if (context.mounted) showSnack(context, e.message);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('حذف الوجبة؟'),
                  content: Text('هتتحذف "${item.name}" من المنيو.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('رجوع')),
                    FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('حذف')),
                  ],
                ),
              );
              if (ok != true) return;
              try {
                final archived = await ref.read(partnerRepositoryProvider).deleteItem(item.id);
                ref.invalidate(menuProvider(restaurantId));
                if (context.mounted) {
                  showSnack(context, archived ? 'الوجبة في طلبات قديمة، فاتخبّت بدل الحذف' : 'تم حذف الوجبة');
                }
              } on ApiException catch (e) {
                if (context.mounted) showSnack(context, e.message);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SectionSheet extends ConsumerStatefulWidget {
  const _SectionSheet({required this.restaurantId});

  final String restaurantId;

  @override
  ConsumerState<_SectionSheet> createState() => _SectionSheetState();
}

class _SectionSheetState extends ConsumerState<_SectionSheet> {
  final _name = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      showSnack(context, 'اكتب اسم القسم');
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(partnerRepositoryProvider).createSection(widget.restaurantId, _name.text.trim());
      ref.invalidate(menuProvider(widget.restaurantId));
      if (mounted) Navigator.of(context).pop();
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
        Text('قسم جديد', style: AppText.title(21)),
        const SizedBox(height: 14),
        AppTextField(controller: _name, label: 'اسم القسم (برجر، مشروبات...)', icon: Icons.category_outlined),
        const SizedBox(height: 18),
        PrimaryButton(label: 'إضافة القسم', onPressed: _save, loading: _loading),
      ],
    );
  }
}

class _ItemSheet extends ConsumerStatefulWidget {
  const _ItemSheet({required this.restaurantId, required this.sectionId, this.item});

  final String restaurantId;
  final String sectionId;
  final MenuItemModel? item;

  @override
  ConsumerState<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<_ItemSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.item?.name ?? '');
  late final TextEditingController _description = TextEditingController(text: widget.item?.description ?? '');
  late final TextEditingController _price = TextEditingController(
    text: widget.item == null ? '' : widget.item!.price.toStringAsFixed(widget.item!.price % 1 == 0 ? 0 : 2),
  );
  final List<(TextEditingController, TextEditingController)> _extras = [];
  bool _loading = false;

  bool get _editing => widget.item != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    for (final e in _extras) {
      e.$1.dispose();
      e.$2.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final price = double.tryParse(_price.text.trim());
    if (_name.text.trim().isEmpty || price == null || price <= 0) {
      showSnack(context, 'اكتب اسم الوجبة وسعرها');
      return;
    }
    setState(() => _loading = true);
    final repo = ref.read(partnerRepositoryProvider);
    try {
      if (_editing) {
        await repo.updateItem(widget.item!.id, {
          'name': _name.text.trim(),
          'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
          'price': price,
        });
      } else {
        await repo.createItem(
          sectionId: widget.sectionId,
          name: _name.text.trim(),
          description: _description.text.trim(),
          price: price,
          extras: [
            for (final e in _extras)
              if (e.$1.text.trim().isNotEmpty)
                {'name': e.$1.text.trim(), 'price': double.tryParse(e.$2.text.trim()) ?? 0},
          ],
        );
      }
      ref.invalidate(menuProvider(widget.restaurantId));
      if (mounted) Navigator.of(context).pop();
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
        Text(_editing ? 'تعديل الوجبة' : 'وجبة جديدة', style: AppText.title(21)),
        const SizedBox(height: 14),
        AppTextField(controller: _name, label: 'اسم الوجبة', icon: Icons.fastfood_outlined),
        const SizedBox(height: 10),
        AppTextField(controller: _description, label: 'الوصف (اختياري)', icon: Icons.notes_rounded),
        const SizedBox(height: 10),
        AppTextField(
          controller: _price,
          label: 'السعر (ج.م)',
          icon: Icons.sell_outlined,
          keyboardType: TextInputType.number,
        ),
        if (!_editing) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Text('إضافات (اختياري)', style: AppText.title(16)),
              const Spacer(),
              if (_extras.length < 5)
                TextButton.icon(
                  onPressed: () => setState(() => _extras.add((TextEditingController(), TextEditingController()))),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة'),
                ),
            ],
          ),
          for (final e in _extras)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(flex: 3, child: AppTextField(controller: e.$1, label: 'الاسم (جبنة زيادة)')),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: AppTextField(controller: e.$2, label: 'السعر', keyboardType: TextInputType.number),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 18),
        PrimaryButton(label: _editing ? 'حفظ التعديل' : 'إضافة الوجبة', onPressed: _save, loading: _loading),
      ],
    );
  }
}