import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/features/partner/data/partner_models.dart';
import 'package:smart_delivery/features/partner/data/partner_repository.dart';

final partnerRepositoryProvider = Provider<PartnerRepository>(
  (ref) => PartnerRepository(FirebaseFirestore.instance),
);

final myRestaurantsProvider = FutureProvider<List<OwnerRestaurant>>(
  (ref) => ref.watch(partnerRepositoryProvider).myRestaurants(),
);

// لحظي: الطلبات الجديدة بتظهر لوحدها
final ownerOrdersProvider = StreamProvider<List<OwnerOrderSummary>>(
  (ref) => ref.watch(partnerRepositoryProvider).ownerOrdersStream(),
);

final ownerOrderProvider = FutureProvider.family<OwnerOrderDetails, String>(
  (ref, id) => ref.watch(partnerRepositoryProvider).ownerOrder(id),
);

final ownerStatsProvider = FutureProvider<OwnerStats>(
  (ref) => ref.watch(partnerRepositoryProvider).stats(),
);

final ownerReviewsProvider = FutureProvider<List<ReviewItem>>(
  (ref) => ref.watch(partnerRepositoryProvider).reviews(),
);

final driverProfileProvider = FutureProvider<DriverProfileModel?>(
  (ref) => ref.watch(partnerRepositoryProvider).driverProfile(),
);

final availableOrdersProvider = StreamProvider<List<DriverOrder>>(
  (ref) => ref.watch(partnerRepositoryProvider).availableOrdersStream(),
);

final currentDeliveryProvider = StreamProvider<DriverOrder?>(
  (ref) => ref.watch(partnerRepositoryProvider).currentDeliveryStream(),
);
final currentDeliveriesProvider = StreamProvider<List<DriverOrder>>(
  (ref) => ref.watch(partnerRepositoryProvider).currentDeliveriesStream(),
);

final earningsProvider = FutureProvider<EarningsModel>(
  (ref) => ref.watch(partnerRepositoryProvider).earnings(),
);

OwnerRestaurant? firstApproved(List<OwnerRestaurant> list) {
  for (final r in list) {
    if (r.approvalStatus == 'APPROVED') return r;
  }
  return null;
}
