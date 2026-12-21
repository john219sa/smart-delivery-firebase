import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/application/favorites_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/data/customer_repository.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

// نفس استعلام الهوم الافتراضي، فبيشارك نفس الكاش
const RestaurantQuery _allRestaurants = (
  categoryId: null,
  search: '',
  sort: 'rating',
);

Future<void> _run(BuildContext context, Future<void> Function() action) async {
  HapticFeedback.selectionClick();
  try {
    await action();
  } on ApiException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  }
}

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text('المفضلة', style: AppText.title(26)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                _TabPill(
                  label: 'المطاعم',
                  icon: Icons.storefront_rounded,
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                const SizedBox(width: 10),
                _TabPill(
                  label: 'الأكلات',
                  icon: Icons.restaurant_menu_rounded,
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tab == 0
                ? const _FavoriteRestaurants()
                : const _FavoriteItems(),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.text : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.body(
                14,
                color: selected ? Colors.white : AppColors.text,
                weight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarButton extends StatelessWidget {
  const _StarButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox(
        width: 40,
        height: 44,
        child: Icon(Icons.star_rounded, size: 27, color: AppColors.warning),
      ),
    );
  }
}

// ---------------------------------------------------------------- المطاعم

class _FavoriteRestaurants extends ConsumerWidget {
  const _FavoriteRestaurants();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idsAsync = ref.watch(favoriteIdsProvider);
    final allAsync = ref.watch(restaurantsProvider(_allRestaurants));

    return allAsync.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        error: e,
        onRetry: () => ref.invalidate(restaurantsProvider(_allRestaurants)),
      ),
      data: (all) {
        final ids = idsAsync.value ?? const <String>{};
        final list = all.where((r) => ids.contains(r.id)).toList();

        if (list.isEmpty) {
          if (idsAsync.isLoading) return const LoadingView();
          return const EmptyView(
            icon: Icons.star_outline_rounded,
            title: 'مفيش مطاعم مفضلة لسه',
            subtitle: 'اضغط على النجمة في أي مطعم عشان تلاقيه هنا',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: list.length,
          itemBuilder: (context, i) =>
              _FavoriteRestaurantTile(restaurant: list[i]),
        );
      },
    );
  }
}

class _FavoriteRestaurantTile extends ConsumerWidget {
  const _FavoriteRestaurantTile({required this.restaurant});

  final RestaurantSummary restaurant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = restaurant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push('/customer/restaurant/${r.id}'),
        child: Row(
          children: [
            SizedBox(
              width: 68,
              height: 68,
              child: FoodCover(
                categoryEn: r.categoryEn,
                height: 68,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name, style: AppText.title(16)),
                  Text(r.categoryAr ?? '', style: AppText.body(13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      RatingPill(rating: r.ratingAvg),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          r.deliveryFee == 0
                              ? 'توصيل مجاني'
                              : 'توصيل ${egp(r.deliveryFee)}',
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            12.5,
                            color: AppColors.text,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _StarButton(
              onTap: () => _run(
                context,
                () => ref
                    .read(favoritesRepositoryProvider)
                    .setFavorite(r.id, false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- الأكلات

class _FavoriteItems extends ConsumerWidget {
  const _FavoriteItems();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refsAsync = ref.watch(favoriteItemRefsProvider);

    return refsAsync.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        error: e,
        onRetry: () => ref.invalidate(favoriteItemRefsProvider),
      ),
      data: (refs) {
        // تجميع الوجبات حسب المطعم
        final groups = <String, Set<String>>{};
        for (final r in refs) {
          if (r.restaurantId.isEmpty) continue;
          groups.putIfAbsent(r.restaurantId, () => <String>{}).add(r.itemId);
        }

        if (groups.isEmpty) {
          return const EmptyView(
            icon: Icons.star_outline_rounded,
            title: 'مفيش أكلات مفضلة لسه',
            subtitle: 'اضغط على النجمة جنب أي وجبة في المنيو عشان تلاقيها هنا',
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            for (final e in groups.entries)
              _ItemsGroup(restaurantId: e.key, itemIds: e.value),
          ],
        );
      },
    );
  }
}

class _ItemsGroup extends ConsumerWidget {
  const _ItemsGroup({required this.restaurantId, required this.itemIds});

  final String restaurantId;
  final Set<String> itemIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurantAsync = ref.watch(restaurantProvider(restaurantId));
    final menuAsync = ref.watch(menuProvider(restaurantId));
    final restaurant = restaurantAsync.value;
    final sections = menuAsync.value;

    if (restaurant == null || sections == null) {
      if (restaurantAsync.hasError || menuAsync.hasError) {
        return const SizedBox.shrink();
      }
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    final items = [
      for (final s in sections)
        for (final i in s.items)
          if (itemIds.contains(i.id)) i,
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.push('/customer/restaurant/$restaurantId'),
            child: Padding(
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
                  Expanded(
                    child: Text(restaurant.name, style: AppText.title(18)),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          for (final item in items)
            _FavoriteItemTile(restaurant: restaurant, item: item),
        ],
      ),
    );
  }
}

class _FavoriteItemTile extends ConsumerWidget {
  const _FavoriteItemTile({required this.restaurant, required this.item});

  final RestaurantSummary restaurant;
  final MenuItemModel item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = item.isAvailable;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push('/customer/restaurant/${restaurant.id}'),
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
              _StarButton(
                onTap: () => _run(
                  context,
                  () => ref
                      .read(favoritesRepositoryProvider)
                      .setFavoriteItem(item.id, restaurant.id, false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
