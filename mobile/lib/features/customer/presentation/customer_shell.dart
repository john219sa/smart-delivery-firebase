import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/features/assistant/presentation/assistant_sheet.dart';
import 'package:smart_delivery/features/customer/application/cart_controller.dart';

class CustomerShell extends ConsumerWidget {
  const CustomerShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  // branch = رقم الـ branch في app_router.dart. لو null يبقى ده زرار السلة (بيفتح شاشة، مش تبويب)
  static const _items = [
    (icon: Icons.home_rounded, label: 'الرئيسية', branch: 0),
    (icon: Icons.star_rounded, label: 'المفضلة', branch: 1),
    (icon: Icons.shopping_cart_rounded, label: 'السلة', branch: null),
    (icon: Icons.receipt_long_rounded, label: 'طلباتي', branch: 2),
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
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(22),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              for (final item in _items)
                Expanded(
                  flex:
                      item.branch != null &&
                          navigationShell.currentIndex == item.branch
                      ? 2
                      : 1,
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        height: 50,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: AppGradients.button,
                )
              : null,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: selected ? Colors.white : AppColors.textMuted,
                  size: 24,
                ),
                if (badge > 0)
                  PositionedDirectional(
                    top: -7,
                    end: -9,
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
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: AppText.title(10.5, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title(14, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
