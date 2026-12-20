import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// عمليات إدارة العناوين (حذف / تعديل / تحديد الافتراضي).
/// الإضافة والقراءة لسه في CustomerRepository زي ما هي.
class AddressesRepository {
  CollectionReference<Map<String, dynamic>> _col() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('لازم تسجل دخول الأول');
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('addresses');
  }

  /// بيحذف العنوان، ولو كان هو الافتراضي بيخلّي عنوان تاني افتراضي.
  Future<void> delete(String id) async {
    final col = _col();
    final snap = await col.doc(id).get();
    final wasDefault = snap.data()?['isDefault'] == true;
    await col.doc(id).delete();
    if (wasDefault) {
      final rest = await col.limit(1).get();
      if (rest.docs.isNotEmpty) {
        await rest.docs.first.reference.update({'isDefault': true});
      }
    }
  }

  /// بيخلّي العنوان ده الافتراضي وغيره لأ (عملية واحدة atomic).
  Future<void> setDefault(String id) async {
    final col = _col();
    final all = await col.get();
    final batch = FirebaseFirestore.instance.batch();
    for (final d in all.docs) {
      batch.update(d.reference, {'isDefault': d.id == id});
    }
    await batch.commit();
  }

  /// تعديل الاسم والتفاصيل (ولو اتبعت إحداثيات جديدة بتتحدّث كمان).
  Future<void> update(
    String id, {
    required String label,
    required String street,
    double? lat,
    double? lng,
  }) {
    return _col().doc(id).update({
      'label': label,
      'street': street,
      'lat': ?lat,
      'lng': ?lng,
    });
  }
}
