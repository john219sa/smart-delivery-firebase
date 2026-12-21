import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/theme/dark_palette.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/core/widgets/food_image.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/application/favorites_providers.dart';
import 'package:smart_delivery/features/customer/application/home_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

const _homeBackground = 'assets/images/home_bg.png';
const _dishCardWidth = 160.0;
const _dishCardHeight = 225.0;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String? _categoryId;
  String _search = '';
  String _sort = 'rating';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _search = value.trim());
    });
  }

  void _openRestaurant(String id) => context.push('/customer/restaurant/$id');

  @override
  Widget build(BuildContext context) {
    final query = (categoryId: _categoryId, search: _search, sort: _sort);
    final restaurants = ref.watch(restaurantsProvider(query));
    final categories = ref.watch(categoriesProvider);
    final popular =
        ref.watch(popularDishesProvider).value ?? const <HomeDish>[];
    final allDishes = ref.watch(allDishesProvider).value ?? const <HomeDish>[];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: DarkColors.bg),
          Image.asset(
            _homeBackground,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (context, error, stack) => const SizedBox.shrink(),
          ),
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: DarkColors.card,
              onRefresh: () async {
                ref.invalidate(categoriesProvider);
                ref.invalidate(restaurantsProvider(query));
                ref.invalidate(homeDishesProvider);
                ref.invalidate(bannersProvider);
                try {
                  await ref.read(restaurantsProvider(query).future);
                } catch (_) {}
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  const SliverToBoxAdapter(child: _Header()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearch,
                        textInputAction: TextInputAction.search,
                        cursorColor: AppColors.primary,
                        style: AppText.body(
                          15,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'ابحث عن مطعم أو أكلة...',
                          hintStyle: AppText.body(
                            14.5,
                            color: DarkColors.muted,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primary,
                          ),
                          filled: true,
                          fillColor: DarkColors.card,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(
                              color: DarkColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(
                              color: DarkColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: _BannerCarousel(),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: _SectionTitle('الأقسام الرئيسية'),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 112,
                      child: categories.when(
                        data: (list) => ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          children: [
                            _CategoryTile(
                              label: 'الكل',
                              icon: Icons.apps_rounded,
                              selected: _categoryId == null,
                              onTap: () => setState(() => _categoryId = null),
                            ),
                            for (final c in list)
                              _CategoryTile(
                                label: c.nameAr,
                                icon: categoryIcon(c.nameEn),
                                imageUrl: c.imageUrl,
                                selected: _categoryId == c.id,
                                onTap: () => setState(() => _categoryId = c.id),
                              ),
                          ],
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (e, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),

                  // ---------------- أشهر الأطباق: 7 بيتسحبوا أفقياً ----------------
                  if (popular.isNotEmpty) ...[
                    const SliverToBoxAdapter(
                      child: _SectionTitle('أشهر الأطباق'),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: _dishCardHeight,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: popular.length,
                          separatorBuilder: (context, i) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, i) => SizedBox(
                            width: _dishCardWidth,
                            child: _DishCard(
                              dish: popular[i],
                              onTap: () =>
                                  _openRestaurant(popular[i].restaurantId),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // ---------------- المطاعم: 5 في كل صفحة، والسحب يجيب 5 تانيين ----------------
                  const SliverToBoxAdapter(child: _SectionTitle('المطاعم')),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Row(
                        children: [
                          for (final s in const [
                            ('rating', 'الأعلى تقييماً'),
                            ('newest', 'الأحدث'),
                            ('delivery_fee', 'الأقل توصيلاً'),
                          ])
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: _SortChip(
                                label: s.$2,
                                selected: _sort == s.$1,
                                onTap: () => setState(() => _sort = s.$1),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  restaurants.when(
                    data: (list) => list.isEmpty
                        ? const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.only(top: 20),
                              child: EmptyView(
                                icon: Icons.search_off_rounded,
                                title: 'مفيش مطاعم مطابقة',
                                subtitle: 'جرّب كلمة بحث تانية أو تصنيف مختلف',
                              ),
                            ),
                          )
                        : SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: _RestaurantsPager(
                                key: ValueKey(
                                  '$_categoryId|$_search|$_sort|${list.length}',
                                ),
                                restaurants: list,
                                onOpen: (r) => _openRestaurant(r.id),
                              ),
                            ),
                          ),
                    loading: () =>
                        const SliverToBoxAdapter(child: LoadingView()),
                    error: (e, _) => SliverToBoxAdapter(
                      child: ErrorView(
                        error: e,
                        onRetry: () =>
                            ref.invalidate(restaurantsProvider(query)),
                      ),
                    ),
                  ),

                  // ---------------- كل الأطباق: صفين بيتسحبوا أفقياً ----------------
                  if (allDishes.isNotEmpty) ...[
                    const SliverToBoxAdapter(
                      child: _SectionTitle('كل الأطباق'),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: _dishCardHeight * 2 + 14,
                        child: GridView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 14,
                                mainAxisExtent: _dishCardWidth,
                              ),
                          itemCount: allDishes.length,
                          itemBuilder: (context, i) => _DishCard(
                            dish: allDishes[i],
                            onTap: () =>
                                _openRestaurant(allDishes[i].restaurantId),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // مسافة تحت عشان زرار المساعد ما يغطيش آخر عنصر
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ الهيدر

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses =
        ref.watch(addressesProvider).value ?? const <AddressModel>[];
    AddressModel? current;
    for (final a in addresses) {
      if (a.isDefault) current = a;
    }
    current ??= addresses.isEmpty ? null : addresses.first;
    final label = current?.label ?? 'حدّد عنوانك';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => showSnack(context, 'الإشعارات قريباً'),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DarkColors.card,
                        border: Border.all(color: DarkColors.border),
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                      ),
                    ),
                    PositionedDirectional(
                      top: 9,
                      end: 10,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => context.push('/customer/addresses'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: DarkColors.card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.primary.withAlpha(150)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            13.5,
                            color: Colors.white,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Icon(
            Icons.restaurant_menu_rounded,
            color: Colors.white,
            size: 36,
          ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => const LinearGradient(
              colors: [Color(0xFFFFB066), Color(0xFFFF5A14)],
            ).createShader(rect),
            child: Text('وصلت', style: AppText.display(44)),
          ),
          Text(
            'طعم لذيذ .. في كل وجبة',
            style: AppText.body(
              14,
              color: DarkColors.muted,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        children: [
          Text(title, style: AppText.title(19, color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1.2,
              color: AppColors.primary.withAlpha(90),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ البانر

class _BannerCarousel extends ConsumerStatefulWidget {
  const _BannerCarousel();

  @override
  ConsumerState<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends ConsumerState<_BannerCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      final count = ref.read(bannersProvider).value?.length ?? 0;
      if (count <= 1 || !_controller.hasClients) return;
      _controller.animateToPage(
        (_page + 1) % count,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = ref.watch(bannersProvider).value ?? const <BannerModel>[];
    final pages = banners.isEmpty
        ? <Widget>[const _PromoCard()]
        : [for (final b in banners) _BannerSlide(banner: b)];

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _page = i),
            children: pages,
          ),
        ),
        if (pages.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < pages.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _page ? AppColors.primary : DarkColors.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BannerSlide extends StatelessWidget {
  const _BannerSlide({required this.banner});

  final BannerModel banner;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FoodImage(
            source: banner.imageUrl,
            fallback: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3A2218), Color(0xFFFF6B2C)],
                ),
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xCC000000), Color(0x00000000)],
              ),
            ),
          ),
          if (banner.title.isNotEmpty)
            PositionedDirectional(
              start: 18,
              end: 18,
              bottom: 16,
              child: Text(
                banner.title,
                style: AppText.title(20, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: AppGradients.sunrise,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(90),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: -30,
            bottom: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(30),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('خصم 10%', style: AppText.display(38)),
                      Text(
                        'على أول طلب ليك',
                        style: AppText.body(
                          15,
                          color: Colors.white,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(
                            const ClipboardData(text: 'WELCOME10'),
                          );
                          showSnack(context, 'تم نسخ الكود WELCOME10');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(50),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withAlpha(120),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'WELCOME10',
                                style: AppText.title(13, color: Colors.white),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.copy_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.local_offer_rounded,
                  size: 70,
                  color: Colors.white.withAlpha(225),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ الأقسام

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.imageUrl,
  });

  final String label;
  final IconData icon;
  final String? imageUrl;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 78,
              height: 78,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected ? AppColors.primary : DarkColors.border,
                  width: selected ? 2.2 : 1.2,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(110),
                          blurRadius: 14,
                        ),
                      ]
                    : const [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: FoodImage(
                  source: imageUrl,
                  fallback: ColoredBox(
                    color: DarkColors.card,
                    child: Center(
                      child: Icon(icon, color: AppColors.primary, size: 32),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: AppText.body(
                12.5,
                color: selected ? AppColors.primary : Colors.white,
                weight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ الأطباق

class _DishCard extends StatelessWidget {
  const _DishCard({required this.dish, required this.onTap});

  final HomeDish dish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: DarkColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: DarkColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: FoodImage(
                  source: dish.imageUrl,
                  fallback: _CoverFallback(categoryEn: dish.categoryEn),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.title(15, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      _Stars(rating: dish.ratingAvg),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          dish.restaurantName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(11.5, color: DarkColors.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          egp(dish.price),
                          style: AppText.title(16, color: AppColors.primary),
                        ),
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: AppGradients.button),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: AppColors.warning, size: 15),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: AppText.body(12, color: Colors.white, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _CoverFallback extends StatelessWidget {
  const _CoverFallback({this.categoryEn});

  final String? categoryEn;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF3A2218), Color(0xFFB8470F)],
        ),
      ),
      child: Center(
        child: Icon(
          categoryIcon(categoryEn ?? ''),
          size: 54,
          color: Colors.white.withAlpha(200),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ المطاعم

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : DarkColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : DarkColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppText.body(13, color: Colors.white, weight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// صفحات: كل صفحة فيها 5 مطاعم، والسحب يمين أو شمال بينقل للصفحة اللي بعدها
class _RestaurantsPager extends StatefulWidget {
  const _RestaurantsPager({
    super.key,
    required this.restaurants,
    required this.onOpen,
  });

  final List<RestaurantSummary> restaurants;
  final void Function(RestaurantSummary) onOpen;

  @override
  State<_RestaurantsPager> createState() => _RestaurantsPagerState();
}

class _RestaurantsPagerState extends State<_RestaurantsPager> {
  static const _perPage = 5;
  static const _rowHeight = 112.0;
  static const _gap = 12.0;

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.restaurants;
    final pages = (list.length / _perPage).ceil();
    final rows = list.length < _perPage ? list.length : _perPage;
    final height = rows * _rowHeight + (rows - 1) * _gap;

    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _controller,
            itemCount: pages,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, p) {
              final start = p * _perPage;
              final end = start + _perPage > list.length
                  ? list.length
                  : start + _perPage;
              return Column(
                children: [
                  for (var i = start; i < end; i++) ...[
                    if (i > start) const SizedBox(height: _gap),
                    SizedBox(
                      height: _rowHeight,
                      child: _RestaurantRow(
                        restaurant: list[i],
                        onTap: () => widget.onOpen(list[i]),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        if (pages > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < pages; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _page ? AppColors.primary : DarkColors.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RestaurantRow extends ConsumerWidget {
  const _RestaurantRow({required this.restaurant, required this.onTap});

  final RestaurantSummary restaurant;
  final VoidCallback onTap;

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    bool isFavorite,
  ) async {
    HapticFeedback.selectionClick();
    try {
      await ref
          .read(favoritesRepositoryProvider)
          .setFavorite(restaurant.id, !isFavorite);
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = restaurant;
    final isFavorite = ref.watch(
      favoriteIdsProvider.select((a) => a.value?.contains(r.id) ?? false),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: DarkColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: DarkColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 112,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FoodImage(
                    source: r.coverUrl,
                    fallback: _CoverFallback(categoryEn: r.categoryEn),
                  ),
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: r.isOpen
                            ? AppColors.success
                            : Colors.black.withAlpha(170),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        r.isOpen ? 'مفتوح' : 'مغلق',
                        style: AppText.body(
                          11,
                          color: Colors.white,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title(16, color: Colors.white),
                        ),
                        Text(
                          r.categoryAr ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(12.5, color: DarkColors.muted),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _Stars(rating: r.ratingAvg),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.delivery_dining_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            r.deliveryFee == 0 ? 'مجاني' : egp(r.deliveryFee),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              12.5,
                              color: Colors.white,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 46,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _toggleFavorite(context, ref, isFavorite),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(110),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 24,
                        color: isFavorite ? AppColors.warning : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
