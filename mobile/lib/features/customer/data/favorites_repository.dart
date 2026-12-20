import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_delivery/core/network/api_exception.dart';

/// وجبة مفضلة: id الوجبة + id المطعم اللي بتتبعه
typedef FavoriteItemRef = ({String itemId, String restaurantId});

class FavoritesRepository {
  FavoritesRepository(this._db);

  final FirebaseFirestore _db;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw ApiException('سجّل دخول الأول', code: 'UNAUTHENTICATED');
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _restaurantsCol =>
      _db.collection('users/$_uid/favorites');

  CollectionReference<Map<String, dynamic>> get _itemsCol =>
      _db.collection('users/$_uid/favoriteItems');

  Future<void> _guard(Future<void> Function() fn) async {
    try {
      await fn();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
      }
      if (e.code == 'unavailable') {
        throw ApiException('مفيش اتصال بالإنترنت، حاول تاني', code: 'NETWORK');
      }
      throw ApiException('حصل خطأ غير متوقع، حاول تاني', code: 'UNKNOWN');
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  // ---------------------------------------------------------- المطاعم

  /// لحظي: مجموعة ids المطاعم المفضلة للعميل الحالي
  Stream<Set<String>> idsStream() => _restaurantsCol.snapshots().map(
    (snap) => snap.docs.map((d) => d.id).toSet(),
  );

  /// بيضيف المطعم للمفضلة (value = true) أو بيشيله (value = false)
  Future<void> setFavorite(String restaurantId, bool value) => _guard(() async {
    final ref = _restaurantsCol.doc(restaurantId);
    if (value) {
      await ref.set({
        'restaurantId': restaurantId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.delete();
    }
  });

  // ---------------------------------------------------------- الأكلات

  /// لحظي: الوجبات المفضلة (id الوجبة + id مطعمها)
  Stream<List<FavoriteItemRef>> itemRefsStream() => _itemsCol.snapshots().map(
    (snap) => [
      for (final d in snap.docs)
        (itemId: d.id, restaurantId: '${d.data()['restaurantId'] ?? ''}'),
    ],
  );

  /// بيضيف الوجبة للمفضلة (value = true) أو بيشيلها (value = false)
  Future<void> setFavoriteItem(
    String itemId,
    String restaurantId,
    bool value,
  ) => _guard(() async {
    final ref = _itemsCol.doc(itemId);
    if (value) {
      await ref.set({
        'restaurantId': restaurantId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.delete();
    }
  });
}
