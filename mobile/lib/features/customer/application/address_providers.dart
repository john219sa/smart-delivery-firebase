import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/features/customer/data/addresses_repository.dart';
import 'package:smart_delivery/features/customer/data/location_service.dart';

final addressesRepositoryProvider = Provider<AddressesRepository>(
  (ref) => AddressesRepository(),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);
