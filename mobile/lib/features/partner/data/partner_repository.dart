import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/partner/data/partner_models.dart';

class PartnerRepository {
  PartnerRepository(this._db);

  final FirebaseFirestore _db;
  static const _maxActiveOrders = 3;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw ApiException('سجّل دخول الأول', code: 'UNAUTHENTICATED');
    }
    return user.uid;
  }

  Future<T> _call<T>(Future<T> Function() fn) async {
    try {
      return await fn();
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

  double _toD(Object? v) =>
      v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);

  String _iso(Object? v) {
    if (v is Timestamp) return v.toDate().toUtc().toIso8601String();
    return DateTime.now().toUtc().toIso8601String();
  }

  // ---------------------------------------------------------- helpers

  List<Map<String, dynamic>> _lines(Object? raw) {
    return ((raw as List?) ?? []).map((r) {
      final i = r as Map<String, dynamic>;
      return <String, dynamic>{
        'quantity': i['quantity'],
        'unitPrice': i['unitPrice'],
        'menuItem': {'name': i['name']},
        'extras': [
          for (final e in ((i['extras'] as List?) ?? []))
            {
              'price': (e as Map<String, dynamic>)['price'],
              'extra': {'name': e['name']},
            },
        ],
      };
    }).toList();
  }

  Map<String, dynamic> _summaryJson(String id, Map<String, dynamic> d) => {
    ...d,
    'id': id,
    'createdAt': _iso(d['createdAt']),
    'customer': {'fullName': d['customerName'], 'phone': d['customerPhone']},
    '_count': {'items': ((d['items'] as List?) ?? []).length},
  };

  List<OwnerOrderSummary> _summaries(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map((d) => _summaryJson(d.id, d.data())).toList();
    list.sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'));
    return list.take(50).map(OwnerOrderSummary.fromJson).toList();
  }

  Future<List<String>> _myRestaurantIds() async {
    final snap = await _db
        .collection('restaurants')
        .where('ownerId', isEqualTo: _uid)
        .get();
    return snap.docs.map((d) => d.id).toList();
  }

  // بيدوّر على مستند (قسم أو وجبة) جوه مطاعم صاحب الحساب الحالي بس
  Future<DocumentReference<Map<String, dynamic>>?> _findOwned(
    String sub,
    String docId,
  ) async {
    for (final rid in await _myRestaurantIds()) {
      final ref = _db
          .collection('restaurants')
          .doc(rid)
          .collection(sub)
          .doc(docId);
      if ((await ref.get()).exists) return ref;
    }
    return null;
  }

  List<Map<String, dynamic>> _extras(List<dynamic> extras) => [
    for (var i = 0; i < extras.length; i++)
      {
        'id': '${i + 1}',
        'name': (extras[i] as Map)['name'],
        'price': _toD((extras[i] as Map)['price']),
      },
  ];

  // ---------------------------------------------------------- Restaurant

  Future<List<OwnerRestaurant>> myRestaurants() => _call(() async {
    final snap = await _db
        .collection('restaurants')
        .where('ownerId', isEqualTo: _uid)
        .get();
    return snap.docs
        .map((d) => OwnerRestaurant.fromJson({...d.data(), 'id': d.id}))
        .toList();
  });

  Future<void> applyRestaurant({
    required String categoryId,
    required String name,
    required double deliveryFee,
    String? description,
  }) => _call(() async {
    final cat = await _db.collection('categories').doc(categoryId).get();
    if (!cat.exists) {
      throw ApiException('التصنيف مش موجود', code: 'NOT_FOUND');
    }
    final c = cat.data()!;
    await _db.collection('restaurants').add({
      'ownerId': _uid,
      'categoryId': categoryId,
      'categoryNameAr': c['nameAr'],
      'categoryNameEn': c['nameEn'],
      'name': name,
      'description': (description != null && description.isNotEmpty)
          ? description
          : null,
      'logoUrl': null,
      'coverUrl': null,
      'approvalStatus': 'PENDING',
      'isOpen': false,
      'ratingAvg': 0,
      // Map pin selection is added later; a default Alexandria location is used for now
      'lat': 31.2001,
      'lng': 29.9187,
      'deliveryFee': deliveryFee,
      'workingHours': [
        for (var d = 0; d < 7; d++)
          {'dayOfWeek': d, 'openTime': '10:00', 'closeTime': '23:59'},
      ],
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  Future<void> setOpen(String restaurantId, bool isOpen) => _call(() async {
    final ref = _db.collection('restaurants').doc(restaurantId);
    final doc = await ref.get();
    if (!doc.exists || doc.data()!['ownerId'] != _uid) {
      throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
    }
    await ref.update({'isOpen': isOpen});
  });

  // ---------------------------------------------------------- Orders

  /// بيتحدّث لحظياً: أي طلب جديد أو تغيير حالة بيظهر لوحده
  Stream<List<OwnerOrderSummary>> ownerOrdersStream() {
    return _db
        .collection('orders')
        .where('ownerId', isEqualTo: _uid)
        .snapshots()
        .map(_summaries);
  }

  Future<List<OwnerOrderSummary>> ownerOrders() => _call(() async {
    final snap = await _db
        .collection('orders')
        .where('ownerId', isEqualTo: _uid)
        .get();
    return _summaries(snap);
  });

  Future<OwnerOrderDetails> ownerOrder(String id) => _call(() async {
    final doc = await _db.collection('orders').doc(id).get();
    if (!doc.exists) {
      throw ApiException('الطلب مش موجود', code: 'NOT_FOUND');
    }
    final d = doc.data()!;
    if (d['ownerId'] != _uid) {
      throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
    }
    final addr = (d['address'] as Map<String, dynamic>?) ?? {};
    return OwnerOrderDetails.fromJson({
      ...d,
      'id': doc.id,
      'createdAt': _iso(d['createdAt']),
      'customer': {'fullName': d['customerName'], 'phone': d['customerPhone']},
      'address': {'street': addr['street'] ?? ''},
      'items': _lines(d['items']),
    });
  });

  Future<void> updateOrderStatus(String id, String status) => _call(() async {
    const allowed = {'ACCEPTED', 'REJECTED', 'PREPARING', 'READY'};
    if (!allowed.contains(status)) {
      throw ApiException('حالة الطلب غير صحيحة', code: 'VALIDATION_ERROR');
    }
    final uid = _uid;
    final ref = _db.collection('orders').doc(id);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw ApiException('الطلب مش موجود', code: 'NOT_FOUND');
      }
      final d = snap.data()!;
      if (d['ownerId'] != uid) {
        throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
      }

      final refund =
          status == 'REJECTED' &&
          d['paidByWallet'] == true &&
          d['refunded'] != true;
      tx.update(ref, {
        'status': status,
        'statusHistory': FieldValue.arrayUnion([
          {'status': status, 'changedAt': Timestamp.now()},
        ]),
        if (refund) 'refunded': true,
      });

      if (refund) {
        final customerId = d['customerId'] as String;
        final total = _toD(d['total']);
        tx.update(_db.doc('users/$customerId'), {
          'walletBalance': FieldValue.increment(total),
        });
        tx.set(_db.collection('users/$customerId/walletTransactions').doc(), {
          'type': 'REFUND',
          'amount': total,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  });

  Future<OwnerStats> stats() => _call(() async {
    final snap = await _db
        .collection('orders')
        .where('ownerId', isEqualTo: _uid)
        .get();
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final counts = <String, int>{};
    var delivered = 0;
    var revenue = 0.0;
    for (final doc in snap.docs) {
      final d = doc.data();
      final ts = d['createdAt'];
      final created = ts is Timestamp ? ts.toDate() : now;
      if (created.isBefore(startOfDay)) continue;
      final status = '${d['status']}';
      counts[status] = (counts[status] ?? 0) + 1;
      if (status == 'DELIVERED') {
        delivered++;
        revenue += _toD(d['total']);
      }
    }
    return OwnerStats.fromJson({
      'today': {
        'ordersByStatus': [
          for (final e in counts.entries) {'status': e.key, 'count': e.value},
        ],
        'deliveredOrders': delivered,
        'revenue': revenue,
      },
    });
  });

  Future<List<ReviewItem>> reviews() => _call(() async {
    final snap = await _db
        .collection('reviews')
        .where('ownerId', isEqualTo: _uid)
        .get();
    final list = snap.docs.map((doc) {
      final d = doc.data();
      return {
        'restaurant': d['restaurantName'] ?? '',
        'rating': d['restaurantRating'] ?? 0,
        'comment': d['comment'],
        'createdAt': _iso(d['createdAt']),
        'customerName': d['customerName'] ?? 'عميل',
      };
    }).toList();
    list.sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'));
    return list.take(20).map(ReviewItem.fromJson).toList();
  });

  // ---------------------------------------------------------------- Menu

  Future<void> createSection(String restaurantId, String name) => _call(
    () async {
      final restRef = _db.collection('restaurants').doc(restaurantId);
      final rest = await restRef.get();
      if (!rest.exists || rest.data()!['ownerId'] != _uid) {
        throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
      }
      final existing = await restRef.collection('menuSections').get();
      await restRef.collection('menuSections').add({
        'name': name,
        'sortOrder': existing.docs.length,
      });
    },
  );

  Future<void> createItem({
    required String sectionId,
    required String name,
    required double price,
    required List<Map<String, dynamic>> extras,
    String? description,
  }) => _call(() async {
    final sectionRef = await _findOwned('menuSections', sectionId);
    if (sectionRef == null) {
      throw ApiException('القسم مش موجود', code: 'NOT_FOUND');
    }
    await sectionRef.parent.parent!.collection('menuItems').add({
      'sectionId': sectionId,
      'name': name,
      'description': (description != null && description.isNotEmpty)
          ? description
          : null,
      'price': price,
      'imageUrl': null,
      'isAvailable': true,
      'extras': _extras(extras),
    });
  });

  Future<void> updateItem(String id, Map<String, dynamic> data) =>
      _call(() async {
        final ref = await _findOwned('menuItems', id);
        if (ref == null) {
          throw ApiException('الوجبة مش موجودة', code: 'NOT_FOUND');
        }
        final update = {...data};
        if (update['extras'] is List) {
          update['extras'] = _extras(update['extras'] as List);
        }
        await ref.update(update);
      });

  // بترجّع true لو الوجبة اتخفت بس (لأن طلبات قديمة بتستخدمها)
  Future<bool> deleteItem(String id) => _call(() async {
    final ref = await _findOwned('menuItems', id);
    if (ref == null) {
      throw ApiException('الوجبة مش موجودة', code: 'NOT_FOUND');
    }
    final orders = await _db
        .collection('orders')
        .where('ownerId', isEqualTo: _uid)
        .get();
    final used = orders.docs.any(
      (o) => ((o.data()['items'] as List?) ?? []).any(
        (i) => (i as Map)['menuItemId'] == id,
      ),
    );
    if (used) {
      await ref.update({'isAvailable': false});
      return true;
    }
    await ref.delete();
    return false;
  });

  // ---------------------------------------------- لسه على الباك إند القديم

  Future<WalletModel> withdraw(double amount) => _call(() async {
    if (amount <= 0) {
      throw ApiException('اكتب مبلغ صحيح', code: 'VALIDATION_ERROR');
    }
    final uid = _uid;
    final userRef = _db.doc('users/$uid');

    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final balance = _toD(snap.data()?['walletBalance']);
      if (balance < amount) {
        throw ApiException('رصيدك غير كافي', code: 'INSUFFICIENT_BALANCE');
      }
      tx.update(userRef, {'walletBalance': FieldValue.increment(-amount)});
      tx.set(_db.collection('users/$uid/walletTransactions').doc(), {
        'type': 'WITHDRAWAL',
        'amount': amount,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    final after = await userRef.get();
    return WalletModel.fromJson({
      'balance': after.data()?['walletBalance'] ?? 0,
      'loyaltyPoints': after.data()?['loyaltyPoints'] ?? 0,
    });
  });

  // -------------------------------------------------------------- Driver

  Map<String, dynamic> _driverOrderJson(String id, Map<String, dynamic> d) {
    final addr = (d['address'] as Map<String, dynamic>?) ?? {};
    return {
      ...d,
      'id': id,
      'restaurant': {'name': d['restaurantName']},
      'address': {'street': addr['street'] ?? ''},
      'customer': {'fullName': d['customerName'], 'phone': d['customerPhone']},
      'items': [
        for (final raw in ((d['items'] as List?) ?? []))
          {
            'quantity': (raw as Map<String, dynamic>)['quantity'],
            'menuItem': {'name': raw['name']},
          },
      ],
    };
  }

  Future<DriverProfileModel?> driverProfile() => _call(() async {
    final uid = _uid;
    final results = await Future.wait([
      _db.doc('driverProfiles/$uid').get(),
      _db.doc('users/$uid').get(),
    ]);
    if (!results[0].exists) return null;
    final u = results[1].data() ?? {};
    return DriverProfileModel.fromJson({
      ...results[0].data()!,
      'user': {'fullName': u['fullName'], 'phone': u['phone']},
    });
  });

  Future<void> applyDriver({
    required String vehicleType,
    required String plateNumber,
    required String licenseNumber,
    required String nationalId,
  }) => _call(() async {
    await _db.doc('driverProfiles/$_uid').set({
      'vehicleType': vehicleType,
      'plateNumber': plateNumber,
      'licenseUrl': licenseNumber,
      'nationalIdUrl': nationalId,
      'approvalStatus': 'PENDING',
      'isOnline': false,
      'lat': null,
      'lng': null,
      'ratingAvg': 0,
      'deliveries': 0,
    });
  });

  Future<void> setOnline(bool online) => _call(() async {
    await _db.doc('driverProfiles/$_uid').update({'isOnline': online});
  });

  /// الطلبات الجاهزة اللي لسه مفيش سواق خدها (لحظي)
  Stream<List<DriverOrder>> availableOrdersStream() {
    return _db
        .collection('orders')
        .where('status', isEqualTo: 'READY')
        .snapshots()
        .map((snap) {
          final docs = snap.docs
              .where((d) => d.data()['driverId'] == null)
              .toList();
          docs.sort(
            (a, b) =>
                _iso(a.data()['createdAt'])
                    .compareTo(_iso(b.data()['createdAt'])),
          );
          return docs
              .map(
                (d) => DriverOrder.fromJson(_driverOrderJson(d.id, d.data())),
              )
              .toList();
        });
  }

  /// كل توصيلات السواق الجارية (لحظي)
  Stream<List<DriverOrder>> currentDeliveriesStream() {
    return _db
        .collection('orders')
        .where('driverId', isEqualTo: _uid)
        .snapshots()
        .map((snap) {
          final active = snap.docs.where((d) {
            final s = d.data()['status'];
            return s != 'DELIVERED' && s != 'CANCELLED' && s != 'REJECTED';
          }).toList();
          active.sort(
            (a, b) =>
                _iso(a.data()['createdAt'])
                    .compareTo(_iso(b.data()['createdAt'])),
          );
          return active
              .map(
                (d) => DriverOrder.fromJson(_driverOrderJson(d.id, d.data())),
              )
              .toList();
        });
  }

  /// للتوافق مع الشاشات القديمة: أول توصيلة بس
  Stream<DriverOrder?> currentDeliveryStream() =>
      currentDeliveriesStream().map((l) => l.isEmpty ? null : l.first);

  Future<List<DriverOrder>> availableOrders() =>
      _call(() => availableOrdersStream().first);

  Future<List<DriverOrder>> currentDeliveries() =>
      _call(() => currentDeliveriesStream().first);

  Future<DriverOrder?> currentDelivery() =>
      _call(() => currentDeliveryStream().first);

  Future<void> acceptOrder(String id) => _call(() async {
    final uid = _uid;
    final profile = await _db.doc('driverProfiles/$uid').get();
    if (!profile.exists || profile.data()!['approvalStatus'] != 'APPROVED') {
      throw ApiException('حسابك لسه مش معتمد', code: 'NOT_APPROVED');
    }
    final userDoc = await _db.doc('users/$uid').get();
    final u = userDoc.data() ?? {};
    final mine = await _db
        .collection('orders')
        .where('driverId', isEqualTo: uid)
        .get();
    final activeCount = mine.docs.where((d) {
      final s = d.data()['status'];
      return s != 'DELIVERED' && s != 'CANCELLED' && s != 'REJECTED';
    }).length;
    if (activeCount >= _maxActiveOrders) {
      throw ApiException(
        'مينفعش تاخد أكتر من $_maxActiveOrders طلبات في نفس الوقت، سلّم طلب الأول',
        code: 'TOO_MANY_ORDERS',
      );
    }
    final ref = _db.collection('orders').doc(id);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw ApiException('الطلب مش موجود', code: 'NOT_FOUND');
      }
      final d = snap.data()!;
      if (d['status'] != 'READY' || d['driverId'] != null) {
        throw ApiException('الطلب ده اتاخد من سواق تاني', code: 'ORDER_TAKEN');
      }
      tx.update(ref, {
        'driverId': uid,
        'driverName': u['fullName'] ?? '',
        'driverPhone': u['phone'] ?? '',
      });
    });
  });

  Future<void> driverStatus(String id, String status) => _call(() async {
    const allowed = {'PICKED_UP', 'ON_THE_WAY', 'DELIVERED'};
    if (!allowed.contains(status)) {
      throw ApiException('حالة الطلب غير صحيحة', code: 'VALIDATION_ERROR');
    }
    final uid = _uid;
    final ref = _db.collection('orders').doc(id);
    final doc = await ref.get();
    if (!doc.exists) {
      throw ApiException('الطلب مش موجود', code: 'NOT_FOUND');
    }
    final d = doc.data()!;
    if (d['driverId'] != uid) {
      throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
    }

    final batch = _db.batch();
    batch.update(ref, {
      'status': status,
      'statusHistory': FieldValue.arrayUnion([
        {'status': status, 'changedAt': Timestamp.now()},
      ]),
    });

    if (status == 'DELIVERED') {
      final fee = _toD(d['deliveryFee']);
      batch.set(_db.collection('users/$uid/walletTransactions').doc(), {
        'type': 'EARNING',
        'amount': fee,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.update(_db.doc('users/$uid'), {
        'walletBalance': FieldValue.increment(fee),
      });
      batch.update(_db.doc('driverProfiles/$uid'), {
        'deliveries': FieldValue.increment(1),
      });

      // نقاط الولاء للعميل: نقطة لكل 10 جنيه
      final customerId = d['customerId'];
      final points = (_toD(d['total']) / 10).floor();
      if (customerId is String && points > 0) {
        batch.update(_db.doc('users/$customerId'), {
          'loyaltyPoints': FieldValue.increment(points),
        });
      }
    }
    await batch.commit();
  });

  Future<EarningsModel> earnings() => _call(() async {
    final uid = _uid;
    final results = await Future.wait([
      _db.collection('users/$uid/walletTransactions').get(),
      _db.doc('users/$uid').get(),
    ]);
    final txSnap = results[0] as QuerySnapshot<Map<String, dynamic>>;
    final userDoc = results[1] as DocumentSnapshot<Map<String, dynamic>>;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    var total = 0.0;
    var today = 0.0;
    final txs = <Map<String, dynamic>>[];

    for (final doc in txSnap.docs) {
      final d = doc.data();
      final ts = d['createdAt'];
      final created = ts is Timestamp ? ts.toDate() : now;
      if (d['type'] == 'EARNING') {
        final amount = _toD(d['amount']);
        total += amount;
        if (!created.isBefore(startOfDay)) today += amount;
      }
      txs.add({
        'type': d['type'],
        'amount': d['amount'],
        'createdAt': _iso(d['createdAt']),
      });
    }
    txs.sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'));

    return EarningsModel.fromJson({
      'balance': userDoc.data()?['walletBalance'] ?? 0,
      'total': total,
      'today': today,
      'transactions': txs,
    });
  });
}
