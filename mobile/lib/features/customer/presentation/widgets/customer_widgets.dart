import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/utils/format.dart';
import 'package:smart_delivery/features/customer/application/cart_controller.dart';
import 'package:smart_delivery/features/customer/domain/order_status.dart';

IconData categoryIcon(String? nameEn) => switch (nameEn) {
  'Burgers' => Icons.lunch_dining_rounded,
  'Pizza' => Icons.local_pizza_rounded,
  'Chicken' => Icons.set_meal_rounded,
  'Egyptian' => Icons.ramen_dining_rounded,
  'Desserts' => Icons.icecream_rounded,
  'Healthy' => Icons.eco_rounded,
  _ => Icons.restaurant_rounded,
};

// Gradient cover with a big category icon (used until real photos are added)
class FoodCover extends StatelessWidget {
  const FoodCover({
    super.key,
    required this.categoryEn,
    required this.height,
    this.borderRadius,
  });

  final String? categoryEn;
  final double height;
  final BorderRadius? borderRadius;

  static const _palettes = [
    AppGradients.sunrise,
    AppGradients.sunset,
    AppGradients.ember,
    AppGradients.night,
  ];

  @override
  Widget build(BuildContext context) {
    final index =
        (categoryEn ?? '').codeUnits.fold<int>(0, (a, b) => a + b) %
        _palettes.length;

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: _palettes[index],
                ),
              ),
            ),
            Positioned(
              right: -20,
              bottom: -26,
              child: Icon(
                categoryIcon(categoryEn),
                size: height * 0.95,
                color: Colors.white.withAlpha(36),
              ),
            ),
            Center(
              child: Icon(
                categoryIcon(categoryEn),
                size: height * 0.36,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.warning.withAlpha(35),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.warning, size: 17),
          const SizedBox(width: 3),
          Text(
            rating == 0 ? 'جديد' : rating.toStringAsFixed(1),
            style: AppText.body(
              13,
              color: AppColors.text,
              weight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), color: color, size: 16),
          const SizedBox(width: 5),
          Text(
            statusLabel(status),
            style: AppText.body(12.5, color: color, weight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 46, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: AppText.title(19)),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: AppText.body(14),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error is ApiException
        ? (error as ApiException).message
        : 'حصل خطأ، حاول تاني';
    return EmptyView(
      icon: Icons.wifi_off_rounded,
      title: message,
      action: TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('إعادة المحاولة'),
      ),
    );
  }
}

// "View cart" bar, shown only when the cart has items
class CartBar extends ConsumerWidget {
  const CartBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    if (cart.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: AppGradients.button,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(100),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(60),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${cart.count}',
                  style: AppText.title(15, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Text('عرض السلة', style: AppText.title(16, color: Colors.white)),
              const Spacer(),
              Text(
                egp(cart.subtotal),
                style: AppText.title(16, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// White bottom sheet container with a drag handle
class SheetContainer extends StatelessWidget {
  const SheetContainer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: AppColors.primary.withAlpha(90))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 16),
            Flexible(child: SingleChildScrollView(child: child)),
          ],
        ),
      ),
    );
  }
}

Future<T?> showAppSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SheetContainer(child: child),
    ),
  );
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// Card used across the customer screens
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }
}

class PriceRow extends StatelessWidget {
  const PriceRow(
    this.label,
    this.value, {
    super.key,
    this.bold = false,
    this.color,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? AppText.title(17, color: color ?? AppColors.text)
        : AppText.body(
            14,
            color: color ?? AppColors.text,
            weight: FontWeight.w600,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(value, style: style),
        ],
      ),
    );
  }
}

String shortId(String id) =>
    id.replaceAll('-', '').substring(0, 6).toUpperCase();

String paymentLabel(String m) => switch (m) {
  'CASH' => 'كاش عند الاستلام',
  'WALLET' => 'من المحفظة',
  'CARD' => 'بطاقة',
  _ => m,
};

String userInitial(String name) => name.trim().isEmpty ? '؟' : name.trim()[0];

// Used by cart and checkout for the restaurant header
String cartRestaurantName(CartState cart) => cart.restaurant?.name ?? '';
