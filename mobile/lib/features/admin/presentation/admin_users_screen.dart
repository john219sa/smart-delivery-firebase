import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/features/admin/application/admin_providers.dart';
import 'package:smart_delivery/features/admin/data/admin_models.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String? _role;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _query = v.trim());
    });
  }

  Future<void> _toggle(AdminUser user, bool active) async {
    try {
      await ref.read(adminRepositoryProvider).setUserActive(user.id, active);
      ref.invalidate(adminUsersProvider);
      if (mounted) showSnack(context, active ? 'تم تفعيل الحساب' : 'تم إيقاف الحساب');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = (role: _role, search: _query);
    final users = ref.watch(adminUsersProvider(query));

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Text('المستخدمين', style: AppText.title(26)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو الإيميل أو الموبايل',
                hintStyle: AppText.body(14, color: const Color(0xFF9C9086)),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                filled: true,
                fillColor: AppColors.field,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              children: [
                for (final r in const [
                  (null, 'الكل'),
                  ('CUSTOMER', 'عملاء'),
                  ('RESTAURANT', 'مطاعم'),
                  ('DRIVER', 'سائقين'),
                  ('ADMIN', 'أدمن'),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _role = r.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _role == r.$1 ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _role == r.$1 ? AppColors.text : AppColors.border),
                        ),
                        child: Text(
                          r.$2,
                          style: AppText.body(13, color: _role == r.$1 ? Colors.white : AppColors.text, weight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: users.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminUsersProvider(query))),
              data: (list) => list.isEmpty
                  ? const EmptyView(icon: Icons.person_search_rounded, title: 'مفيش مستخدمين مطابقين')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final u = list[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: u.isActive ? const LinearGradient(colors: AppGradients.button) : null,
                                    color: u.isActive ? null : AppColors.textMuted.withAlpha(90),
                                  ),
                                  child: Text(userInitial(u.fullName), style: AppText.title(20, color: Colors.white)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(child: Text(u.fullName, overflow: TextOverflow.ellipsis, style: AppText.title(15.5))),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary.withAlpha(25),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(roleSingular(u.role),
                                                style: AppText.body(11, color: AppColors.primaryDark, weight: FontWeight.w900)),
                                          ),
                                        ],
                                      ),
                                      Text(u.email, overflow: TextOverflow.ellipsis, style: AppText.body(12.5)),
                                    ],
                                  ),
                                ),
                                if (u.role != 'ADMIN')
                                  Switch(
                                    value: u.isActive,
                                    activeTrackColor: AppColors.success,
                                    inactiveTrackColor: AppColors.border,
                                    onChanged: (v) => _toggle(u, v),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}