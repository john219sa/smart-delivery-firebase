import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/theme/dark_palette.dart';
import 'package:smart_delivery/features/assistant/presentation/assistant_sheet.dart';
import 'package:smart_delivery/features/customer/application/cart_controller.dart';

class CustomerShell extends ConsumerWidget {
  const CustomerShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  // branch = رقم الـ branch في app_router.dart. لو null يبقى ده زرار السلة (بيفتح شاشة، مش تبويب)
  static const _items = [
    (icon: Icons.home_rounded, label: 'الرئيسية', branch: 0),
    (icon: Icons.receipt_long_rounded, label: 'طلباتي', branch: 2),
    (icon: Icons.star_rounded, label: 'المفضلة', branch: 1),
    (icon: Icons.shopping_cart_rounded, label: 'السلة', branch: null),
    (icon: Icons.person_rounded, label: 'حسابي', branch: 3),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartProvider.select((c) => c.count));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: navigationShell,
      // في الواجهة العربية (RTL) الـ endFloat بيطلع تحت على الشمال
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: AssistantButton(
        onTap: () => showAssistantSheet(context),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: DarkColors.nav,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(
            top: BorderSide(color: AppColors.primary.withAlpha(90)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                for (final item in _items)
                  Expanded(
                    child: _NavItem(
                      icon: item.icon,
                      label: item.label,
                      selected:
                          item.branch != null &&
                          navigationShell.currentIndex == item.branch,
                      badge: item.branch == null ? cartCount : 0,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        final branch = item.branch;
                        if (branch == null) {
                          context.push('/customer/cart');
                        } else {
                          navigationShell.goBranch(
                            branch,
                            initialLocation:
                                branch == navigationShell.currentIndex,
                          );
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : DarkColors.muted;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: selected ? 26 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 5),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 26),
                if (badge > 0)
                  PositionedDirectional(
                    top: -6,
                    end: -10,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: DarkColors.nav, width: 1.5),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: AppText.title(10.5, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(11.5, color: color, weight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
