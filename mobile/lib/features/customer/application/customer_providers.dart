import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/data/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepository(FirebaseFirestore.instance),
);

final categoriesProvider = FutureProvider<List<CategoryModel>>(
  (ref) => ref.watch(customerRepositoryProvider).categories(),
);

final restaurantsProvider =
    FutureProvider.family<List<RestaurantSummary>, RestaurantQuery>(
      (ref, query) => ref.watch(customerRepositoryProvider).restaurants(query),
    );

final restaurantProvider = FutureProvider.family<RestaurantSummary, String>(
  (ref, id) => ref.watch(customerRepositoryProvider).restaurant(id),
);

final menuProvider = FutureProvider.family<List<MenuSectionModel>, String>(
  (ref, id) => ref.watch(customerRepositoryProvider).menu(id),
);

final addressesProvider = FutureProvider<List<AddressModel>>((ref) async {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (uid == null) return const <AddressModel>[];
  return ref.watch(customerRepositoryProvider).addresses();
});

final ordersProvider = StreamProvider<List<OrderSummary>>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (uid == null) return const Stream<List<OrderSummary>>.empty();
  return ref.watch(customerRepositoryProvider).ordersStream();
});

final orderProvider = StreamProvider.family<OrderDetails, String>(
  (ref, id) => ref.watch(customerRepositoryProvider).orderStream(id),
);

final walletProvider = StreamProvider<WalletModel>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (uid == null) return const Stream<WalletModel>.empty();
  return ref.watch(customerRepositoryProvider).walletStream();
});
