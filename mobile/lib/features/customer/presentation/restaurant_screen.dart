import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/customer/application/cart_controller.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/application/favorites_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class RestaurantScreen extends ConsumerWidget {
  const RestaurantScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurantAsync = ref.watch(restaurantProvider(id));
    final menuAsync = ref.watch(menuProvider(id));

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        child: CartBar(onTap: () => context.push('/customer/cart')),
      ),
      body: restaurantAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(restaurantProvider(id)),
        ),
        data: (r) => CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 230,
              backgroundColor: AppColors.primary,
              automaticallyImplyLeading: false,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(230),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsetsDirectional.only(
                  start: 60,
                  bottom: 14,
                ),
                title: Text(
                  r.name,
                  style: AppText.title(18, color: Colors.white),
                ),
                background: FoodCover(categoryEn: r.categoryEn, height: 230),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RatingPill(rating: r.ratingAvg),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.delivery_dining_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            r.deliveryFee == 0
                                ? 'توصيل مجاني'
                                : egp(r.deliveryFee),
                            style: AppText.body(
                              13.5,
                              color: AppColors.text,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  (r.isOpen
                                          ? AppColors.success
                                          : AppColors.error)
                                      .withAlpha(30),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              r.isOpen ? 'مفتوح الآن' : 'مغلق',
                              style: AppText.body(
                                12.5,
                                color: r.isOpen
                                    ? AppColors.success
                                    : AppColors.error,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if ((r.description ?? '').isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(r.description!, style: AppText.body(14)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            menuAsync.when(
              loading: () => const SliverToBoxAdapter(child: LoadingView()),
              error: (e, _) => SliverToBoxAdapter(
                child: ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(menuProvider(id)),
                ),
              ),
              data: (sections) => SliverList.builder(
                itemCount: sections.length,
                itemBuilder: (context, i) =>
                    _SectionBlock(restaurant: r, section: sections[i]),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({required this.restaurant, required this.section});

  final RestaurantSummary restaurant;
  final MenuSectionModel section;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10, top: 4),
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 22,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppGradients.button,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(section.name, style: AppText.title(19)),
              ],
            ),
          ),
          for (final item in section.items)
            _MenuItemTile(restaurant: restaurant, item: item),
        ],
      ),
    );
  }
}

class _MenuItemTile extends ConsumerWidget {
  const _MenuItemTile({required this.restaurant, required this.item});

  final RestaurantSummary restaurant;
  final MenuItemModel item;

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    bool isFavorite,
  ) async {
    HapticFeedback.selectionClick();
    try {
      await ref
          .read(favoritesRepositoryProvider)
          .setFavoriteItem(item.id, restaurant.id, !isFavorite);
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = item.isAvailable;
    final isFavorite = ref.watch(
      favoriteItemIdsProvider.select((s) => s.contains(item.id)),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: enabled
            ? () => showAppSheet<void>(
                context,
                _ItemSheet(restaurant: restaurant, item: item),
              )
            : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: AppText.title(16)),
                    if ((item.description ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(13),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      enabled ? egp(item.price) : 'غير متاح حالياً',
                      style: AppText.title(15, color: AppColors.primaryDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _toggleFavorite(context, ref, isFavorite),
                child: SizedBox(
                  width: 40,
                  height: 44,
                  child: Icon(
                    isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 27,
                    color: isFavorite ? AppColors.warning : AppColors.textMuted,
                  ),
                ),
              ),
              if (enabled) ...[
                const SizedBox(width: 4),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: AppGradients.button,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(90),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemSheet extends ConsumerStatefulWidget {
  const _ItemSheet({required this.restaurant, required this.item});

  final RestaurantSummary restaurant;
  final MenuItemModel item;

  @override
  ConsumerState<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<_ItemSheet> {
  int _quantity = 1;
  final Set<String> _extraIds = {};

  List<ExtraModel> get _selectedExtras =>
      widget.item.extras.where((e) => _extraIds.contains(e.id)).toList();

  double get _total =>
      (widget.item.price + _selectedExtras.fold(0.0, (s, e) => s + e.price)) *
      _quantity;

  Future<void> _add() async {
    if (!widget.restaurant.isOpen) {
      showSnack(context, 'المطعم مغلق حالياً');
      return;
    }

    final cart = ref.read(cartProvider);
    if (!cart.isEmpty && cart.restaurant!.id != widget.restaurant.id) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('تبدأ سلة جديدة؟'),
          content: Text(
            'سلتك فيها طلب من ${cart.restaurant!.name}. لو كمّلت هتتفضى السلة القديمة.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('تفضية وإضافة'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }

    ref
        .read(cartProvider.notifier)
        .add(
          widget.restaurant,
          CartLine(
            item: widget.item,
            extras: _selectedExtras,
            quantity: _quantity,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.name, style: AppText.title(22)),
        if ((item.description ?? '').isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(item.description!, style: AppText.body(14)),
        ],
        const SizedBox(height: 6),
        Text(
          egp(item.price),
          style: AppText.title(18, color: AppColors.primaryDark),
        ),
        if (item.extras.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('إضافات', style: AppText.title(17)),
          const SizedBox(height: 8),
          for (final extra in item.extras)
            GestureDetector(
              onTap: () => setState(() {
                if (!_extraIds.remove(extra.id)) _extraIds.add(extra.id);
              }),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _extraIds.contains(extra.id)
                      ? AppColors.primary.withAlpha(20)
                      : const Color(0xFFFFFCF8),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _extraIds.contains(extra.id)
                        ? AppColors.primary
                        : AppColors.border,
                    width: _extraIds.contains(extra.id) ? 1.6 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _extraIds.contains(extra.id)
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: _extraIds.contains(extra.id)
                          ? AppColors.primary
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        extra.name,
                        style: AppText.body(
                          15,
                          color: AppColors.text,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '+ ${egp(extra.price)}',
                      style: AppText.body(
                        14,
                        color: AppColors.primaryDark,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            _QtyButton(
              icon: Icons.remove_rounded,
              onTap: () =>
                  setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text('$_quantity', style: AppText.title(22)),
            ),
            _QtyButton(
              icon: Icons.add_rounded,
              filled: true,
              onTap: () => setState(
                () => _quantity = _quantity < 20 ? _quantity + 1 : 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: _add,
                child: Container(
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: AppGradients.button,
                    ),
                    borderRadius: BorderRadius.circular(27),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(95),
                        blurRadius: 16,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Text(
                    'أضف للسلة · ${egp(_total)}',
                    style: AppText.title(15.5, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : const Color(0xFFFFFCF8),
          shape: BoxShape.circle,
          border: Border.all(
            color: filled ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Icon(
          icon,
          color: filled ? Colors.white : AppColors.text,
          size: 22,
        ),
      ),
    );
  }
}
