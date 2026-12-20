import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/features/admin/data/admin_models.dart';
import 'package:smart_delivery/features/admin/data/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(FirebaseFirestore.instance),
);

final adminStatsProvider = FutureProvider<AdminStats>(
  (ref) => ref.watch(adminRepositoryProvider).stats(),
);

final adminOrdersProvider = FutureProvider<List<AdminOrderRow>>(
  (ref) => ref.watch(adminRepositoryProvider).recentOrders(),
);

final adminUsersProvider =
    FutureProvider.family<List<AdminUser>, AdminUsersQuery>(
      (ref, query) => ref.watch(adminRepositoryProvider).users(query),
    );

final pendingRestaurantsProvider = FutureProvider<List<PendingRestaurant>>(
  (ref) => ref.watch(adminRepositoryProvider).pendingRestaurants(),
);

final pendingDriversProvider = FutureProvider<List<PendingDriver>>(
  (ref) => ref.watch(adminRepositoryProvider).pendingDrivers(),
);

final couponsProvider = FutureProvider<List<CouponModel>>(
  (ref) => ref.watch(adminRepositoryProvider).coupons(),
);

final ticketsProvider = FutureProvider<List<TicketModel>>(
  (ref) => ref.watch(adminRepositoryProvider).tickets(),
);

String roleLabel(String role) => switch (role) {
  'CUSTOMER' => 'عملاء',
  'RESTAURANT' => 'مطاعم',
  'DRIVER' => 'سائقين',
  'ADMIN' => 'أدمن',
  _ => role,
};

String roleSingular(String role) => switch (role) {
  'CUSTOMER' => 'عميل',
  'RESTAURANT' => 'مطعم',
  'DRIVER' => 'سائق',
  'ADMIN' => 'أدمن',
  _ => role,
};
