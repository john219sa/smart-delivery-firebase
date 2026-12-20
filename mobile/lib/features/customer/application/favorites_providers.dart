import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/customer/data/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(FirebaseFirestore.instance),
);

/// ids المطاعم المفضلة (لحظي). فاضي لو مفيش مستخدم مسجّل دخول.
final favoriteIdsProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (uid == null) return const Stream<Set<String>>.empty();
  return ref.watch(favoritesRepositoryProvider).idsStream();
});

/// الوجبات المفضلة (لحظي): كل واحدة فيها id الوجبة وid مطعمها
final favoriteItemRefsProvider = StreamProvider<List<FavoriteItemRef>>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (uid == null) return const Stream<List<FavoriteItemRef>>.empty();
  return ref.watch(favoritesRepositoryProvider).itemRefsStream();
});

/// ids الوجبات المفضلة بس (للتحقق السريع من حالة النجمة)
final favoriteItemIdsProvider = Provider<Set<String>>((ref) {
  final refs =
      ref.watch(favoriteItemRefsProvider).value ?? const <FavoriteItemRef>[];
  return {for (final r in refs) r.itemId};
});
