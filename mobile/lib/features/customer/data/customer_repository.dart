import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';

typedef RestaurantQuery = ({String? categoryId, String search, String sort});

class CustomerRepository {
  CustomerRepository(this._db);

  final FirebaseFirestore _db;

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

  String _iso(Object? v) {
    if (v is Timestamp) return v.toDate().toUtc().toIso8601String();
    return DateTime.now().toUtc().toIso8601String();
  }

  // ---------------- التصنيفات والمطاعم والمنيو ----------------

  Map<String, dynamic> _restaurantJson(String id, Map<String, dynamic> d) => {
    ...d,
    'id': id,
    'category': {'nameAr': d['categoryNameAr'], 'nameEn': d['categoryNameEn']},
  };

  Future<List<CategoryModel>> categories() => _call(() async {
    final snap = await _db.collection('categories').get();
    return snap.docs
        .map((d) => CategoryModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  });

  Future<List<RestaurantSummary>> restaurants(RestaurantQuery q) => _call(
    () async {
      final snap = await _db
          .collection('restaurants')
          .where('approvalStatus', isEqualTo: 'APPROVED')
          .get();

      var list = snap.docs.map((d) => _restaurantJson(d.id, d.data())).toList();

      if (q.categoryId != null) {
        list = list.where((r) => r['categoryId'] == q.categoryId).toList();
      }

      final s = q.search.trim().toLowerCase();
      if (s.isNotEmpty) {
        list = list
            .where((r) => '${r['name']}'.toLowerCase().contains(s))
            .toList();
      }

      final sort = q.sort.toLowerCase();
      if (sort.contains('rat')) {
        list.sort(
          (a, b) => ((b['ratingAvg'] as num?) ?? 0).compareTo(
            (a['ratingAvg'] as num?) ?? 0,
          ),
        );
      } else if (sort.contains('fee') || sort.contains('deliver')) {
        list.sort(
          (a, b) => ((a['deliveryFee'] as num?) ?? 0).compareTo(
            (b['deliveryFee'] as num?) ?? 0,
          ),
        );
      }

      return list.map(RestaurantSummary.fromJson).toList();
    },
  );

  Future<RestaurantSummary> restaurant(String id) => _call(() async {
    final doc = await _db.collection('restaurants').doc(id).get();
    if (!doc.exists) {
      throw ApiException('المطعم مش موجود', code: 'NOT_FOUND');
    }
    return RestaurantSummary.fromJson(_restaurantJson(doc.id, doc.data()!));
  });

  Future<List<MenuSectionModel>> menu(String id) => _call(() async {
    final ref = _db.collection('restaurants').doc(id);
    final results = await Future.wait([
      ref.collection('menuSections').get(),
      ref.collection('menuItems').get(),
    ]);
    final sections = results[0].docs;
    final items = results[1].docs;

    sections.sort(
      (a, b) => ((a.data()['sortOrder'] as num?) ?? 0).compareTo(
        (b.data()['sortOrder'] as num?) ?? 0,
      ),
    );

    return sections.map((s) {
      final sectionItems = items
          .where((i) => i.data()['sectionId'] == s.id)
          .map((i) => {...i.data(), 'id': i.id})
          .toList();
      return MenuSectionModel.fromJson({
        ...s.data(),
        'id': s.id,
        'items': sectionItems,
      });
    }).toList();
  });

  // ---------------- العناوين ----------------

  Future<List<AddressModel>> addresses() => _call(() async {
    final snap = await _db.collection('users/$_uid/addresses').get();
    final list = snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
    list.sort((a, b) {
      final ad = a['isDefault'] == true ? 0 : 1;
      final bd = b['isDefault'] == true ? 0 : 1;
      return ad.compareTo(bd);
    });
    return list.map(AddressModel.fromJson).toList();
  });

  Future<AddressModel> addAddress({
    required String label,
    required String street,
    required double lat,
    required double lng,
    bool isDefault = false,
  }) => _call(() async {
    final col = _db.collection('users/$_uid/addresses');
    final existing = await col.get();
    final makeDefault = isDefault || existing.docs.isEmpty;

    final batch = _db.batch();
    if (makeDefault) {
      for (final d in existing.docs) {
        batch.update(d.reference, {'isDefault': false});
      }
    }
    final ref = col.doc();
    final data = {
      'label': label,
      'street': street,
      'lat': lat,
      'lng': lng,
      'isDefault': makeDefault,
    };
    batch.set(ref, data);
    await batch.commit();
    return AddressModel.fromJson({...data, 'id': ref.id});
  });

  // ---------------- الكوبونات ----------------

  Future<double> validateCoupon({
    required String code,
    required String restaurantId,
    required double subtotal,
  }) => _call(() async {
    final snap = await _db
        .collection('coupons')
        .where('code', isEqualTo: code.trim().toUpperCase())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) {
      throw ApiException('كود الخصم غير صحيح', code: 'INVALID_COUPON');
    }
    final c = snap.docs.first.data();

    if (c['isActive'] != true) {
      throw ApiException('كود الخصم غير فعّال', code: 'INVALID_COUPON');
    }
    final expires = c['expiresAt'];
    if (expires is Timestamp && expires.toDate().isBefore(DateTime.now())) {
      throw ApiException('كود الخصم منتهي', code: 'INVALID_COUPON');
    }
    final couponRestaurant = c['restaurantId'];
    if (couponRestaurant != null && couponRestaurant != restaurantId) {
      throw ApiException('الكود ده مش متاح للمطعم ده', code: 'INVALID_COUPON');
    }
    final minOrder = ((c['minOrder'] as num?) ?? 0).toDouble();
    if (subtotal < minOrder) {
      throw ApiException(
        'أقل قيمة للطلب لاستخدام الكود هي ${minOrder.toStringAsFixed(0)} ج.م',
        code: 'INVALID_COUPON',
      );
    }

    final value = ((c['discountValue'] as num?) ?? 0).toDouble();
    final discount = c['discountType'] == 'PERCENT'
        ? subtotal * value / 100
        : value;
    return discount > subtotal ? subtotal : discount;
  });

  // ---------------- الطلبات ----------------

  Future<String> createOrder({
    required String restaurantId,
    required String addressId,
    required String paymentMethod,
    required List<CartLine> lines,
    String? couponCode,
    String? notes,
  }) => _call(() async {
    final uid = _uid;

    if (lines.isEmpty) {
      throw ApiException('السلة فاضية', code: 'VALIDATION_ERROR');
    }

    final results = await Future.wait([
      _db.collection('restaurants').doc(restaurantId).get(),
      _db.doc('users/$uid/addresses/$addressId').get(),
      _db.doc('users/$uid').get(),
    ]);
    final restDoc = results[0];
    final addrDoc = results[1];
    final userDoc = results[2];

    if (!restDoc.exists) {
      throw ApiException('المطعم مش موجود', code: 'NOT_FOUND');
    }
    if (!addrDoc.exists) {
      throw ApiException('اختار عنوان توصيل', code: 'VALIDATION_ERROR');
    }
    final rest = restDoc.data()!;
    if (rest['isOpen'] != true) {
      throw ApiException('المطعم مقفول دلوقتي', code: 'RESTAURANT_CLOSED');
    }
    final addr = addrDoc.data()!;
    final user = userDoc.data() ?? {};

    final subtotal = lines.fold<double>(0, (s, l) => s + l.total);
    final deliveryFee = ((rest['deliveryFee'] as num?) ?? 0).toDouble();

    var discount = 0.0;
    final code = couponCode?.trim() ?? '';
    if (code.isNotEmpty) {
      discount = await validateCoupon(
        code: code,
        restaurantId: restaurantId,
        subtotal: subtotal,
      );
    }
    final total = (subtotal + deliveryFee - discount)
        .clamp(0, double.infinity)
        .toDouble();
    final isWallet = paymentMethod == 'WALLET';

    final orderRef = _db.collection('orders').doc();
    final orderData = <String, dynamic>{
      'customerId': uid,
      'customerName': user['fullName'] ?? '',
      'customerPhone': user['phone'] ?? '',
      'restaurantId': restaurantId,
      'restaurantName': rest['name'],
      'ownerId': rest['ownerId'],
      'driverId': null,
      'status': 'PENDING',
      'paymentMethod': paymentMethod,
      'paidByWallet': isWallet,
      'refunded': false,
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'discount': discount,
      'total': total,
      'couponCode': code.isEmpty ? null : code.toUpperCase(),
      'notes': (notes != null && notes.isNotEmpty) ? notes : null,
      'address': {
        'id': addrDoc.id,
        'label': addr['label'],
        'street': addr['street'],
        'lat': addr['lat'],
        'lng': addr['lng'],
      },
      'items': [
        for (final l in lines)
          {
            'menuItemId': l.item.id,
            'name': l.item.name,
            'quantity': l.quantity,
            'unitPrice': l.item.price,
            'extras': [
              for (final e in l.extras)
                {'id': e.id, 'name': e.name, 'price': e.price},
            ],
          },
      ],
      'statusHistory': [
        {'status': 'PENDING', 'changedAt': Timestamp.now()},
      ],
      'review': null,
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (!isWallet) {
      await orderRef.set(orderData);
      return orderRef.id;
    }

    // الدفع بالمحفظة: الخصم وإنشاء الطلب في عملية واحدة
    final userRef = _db.doc('users/$uid');
    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final balance = ((snap.data()?['walletBalance'] as num?) ?? 0).toDouble();
      if (balance < total) {
        throw ApiException(
          'رصيد المحفظة غير كافي',
          code: 'INSUFFICIENT_BALANCE',
        );
      }
      tx.update(userRef, {'walletBalance': FieldValue.increment(-total)});
      tx.set(_db.collection('users/$uid/walletTransactions').doc(), {
        'type': 'PAYMENT',
        'amount': total,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.set(orderRef, orderData);
    });
    return orderRef.id;
  });

  List<OrderSummary> _orderSummaries(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map((d) {
      final data = d.data();
      return {
        ...data,
        'id': d.id,
        'createdAt': _iso(data['createdAt']),
        'restaurant': {'name': data['restaurantName']},
        '_count': {'items': ((data['items'] as List?) ?? []).length},
      };
    }).toList();
    list.sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'));
    return list.take(50).map(OrderSummary.fromJson).toList();
  }

  OrderDetails _orderDetails(DocumentSnapshot<Map<String, dynamic>> doc) {
    if (!doc.exists) {
      throw ApiException('الطلب مش موجود', code: 'NOT_FOUND');
    }
    final d = doc.data()!;
    if (d['customerId'] != _uid) {
      throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
    }

    final items = ((d['items'] as List?) ?? []).map((raw) {
      final i = raw as Map<String, dynamic>;
      return {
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

    final history = ((d['statusHistory'] as List?) ?? []).map((raw) {
      final h = raw as Map<String, dynamic>;
      return {'status': h['status'], 'changedAt': _iso(h['changedAt'])};
    }).toList();

    final addr = (d['address'] as Map<String, dynamic>?) ?? {};

    return OrderDetails.fromJson({
      ...d,
      'id': doc.id,
      'createdAt': _iso(d['createdAt']),
      'restaurant': {'name': d['restaurantName']},
      'address': {'street': addr['street'] ?? ''},
      'driver': d['driverId'] == null
          ? null
          : {'fullName': d['driverName'], 'phone': d['driverPhone']},
      'items': items,
      'statusHistory': history,
    });
  }

  /// لحظي: أي تغيير في طلبات العميل بيظهر لوحده
  Stream<List<OrderSummary>> ordersStream() => _db
      .collection('orders')
      .where('customerId', isEqualTo: _uid)
      .snapshots()
      .map(_orderSummaries);

  /// لحظي: حالة الطلب والسواق بيتحدثوا لوحدهم
  Stream<OrderDetails> orderStream(String id) =>
      _db.collection('orders').doc(id).snapshots().map(_orderDetails);

  Future<List<OrderSummary>> orders() => _call(() => ordersStream().first);

  Future<OrderDetails> order(String id) => _call(() => orderStream(id).first);

  Future<void> cancelOrder(String id) => _call(() async {
    final uid = _uid;
    final ref = _db.collection('orders').doc(id);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw ApiException('الطلب مش موجود', code: 'NOT_FOUND');
      }
      final d = snap.data()!;
      if (d['customerId'] != uid) {
        throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
      }
      if (d['status'] != 'PENDING') {
        throw ApiException(
          'مينفعش تلغي الطلب بعد ما المطعم قبله',
          code: 'CANNOT_CANCEL',
        );
      }

      final refund = d['paidByWallet'] == true && d['refunded'] != true;
      final total = ((d['total'] as num?) ?? 0).toDouble();

      tx.update(ref, {
        'status': 'CANCELLED',
        'statusHistory': FieldValue.arrayUnion([
          {'status': 'CANCELLED', 'changedAt': Timestamp.now()},
        ]),
        if (refund) 'refunded': true,
      });
      if (refund) {
        tx.update(_db.doc('users/$uid'), {
          'walletBalance': FieldValue.increment(total),
        });
        tx.set(_db.collection('users/$uid/walletTransactions').doc(), {
          'type': 'REFUND',
          'amount': total,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  });

  Future<void> review(
    String orderId, {
    required int restaurantRating,
    int? driverRating,
    String? comment,
  }) => _call(() async {
    final uid = _uid;
    final orderRef = _db.collection('orders').doc(orderId);
    final doc = await orderRef.get();
    if (!doc.exists) {
      throw ApiException('الطلب مش موجود', code: 'NOT_FOUND');
    }
    final d = doc.data()!;
    if (d['customerId'] != uid) {
      throw ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
    }
    if (d['status'] != 'DELIVERED') {
      throw ApiException('تقدر تقيّم بعد ما الطلب يوصل', code: 'NOT_DELIVERED');
    }
    if (d['review'] != null) {
      throw ApiException(
        'انت قيّمت الطلب ده قبل كده',
        code: 'ALREADY_REVIEWED',
      );
    }

    final user = (await _db.doc('users/$uid').get()).data() ?? {};
    final cleanComment = (comment != null && comment.isNotEmpty)
        ? comment
        : null;
    final driverId = d['driverId'];

    final batch = _db.batch();
    batch.set(_db.collection('reviews').doc(orderId), {
      'orderId': orderId,
      'customerId': uid,
      'customerName': user['fullName'] ?? 'عميل',
      'restaurantId': d['restaurantId'],
      'restaurantName': d['restaurantName'],
      'ownerId': d['ownerId'],
      'driverId': driverId,
      'restaurantRating': restaurantRating,
      'driverRating': driverRating,
      'comment': cleanComment,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(orderRef, {
      'review': {
        'restaurantRating': restaurantRating,
        'driverRating': driverRating,
        'comment': cleanComment,
      },
    });
    await batch.commit();

    // تحديث متوسط التقييم (لو فشل، التقييم نفسه اتحفظ)
    try {
      final restId = d['restaurantId'] as String;
      final restReviews = await _db
          .collection('reviews')
          .where('restaurantId', isEqualTo: restId)
          .get();
      if (restReviews.docs.isNotEmpty) {
        final sum = restReviews.docs.fold<double>(
          0,
          (s, r) => s + ((r.data()['restaurantRating'] as num?) ?? 0),
        );
        final avg = double.parse(
          (sum / restReviews.docs.length).toStringAsFixed(1),
        );
        await _db.collection('restaurants').doc(restId).update({
          'ratingAvg': avg,
        });
      }

      if (driverId != null && driverRating != null) {
        final driverReviews = await _db
            .collection('reviews')
            .where('driverId', isEqualTo: driverId)
            .get();
        final rated = driverReviews.docs
            .where((r) => r.data()['driverRating'] != null)
            .toList();
        if (rated.isNotEmpty) {
          final sum = rated.fold<double>(
            0,
            (s, r) => s + ((r.data()['driverRating'] as num)),
          );
          final avg = double.parse((sum / rated.length).toStringAsFixed(1));
          await _db.doc('driverProfiles/$driverId').update({'ratingAvg': avg});
        }
      }
    } catch (_) {}
  });

  // ---------------- المحفظة ----------------
  // 10 نقاط = 1 جنيه (زي الباك إند القديم)

  WalletModel _walletFrom(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return WalletModel.fromJson({
      'balance': d['walletBalance'] ?? 0,
      'loyaltyPoints': d['loyaltyPoints'] ?? 0,
    });
  }

  /// لحظي: الرصيد والنقاط بيتحدثوا لوحدهم
  Stream<WalletModel> walletStream() =>
      _db.doc('users/$_uid').snapshots().map(_walletFrom);

  Future<WalletModel> wallet() => _call(() => walletStream().first);

  Future<WalletModel> topup(double amount) => _call(() async {
    if (amount < 10 || amount > 10000) {
      throw ApiException(
        'المبلغ لازم يكون من 10 لـ 10000 جنيه',
        code: 'VALIDATION_ERROR',
      );
    }
    final uid = _uid;
    final batch = _db.batch();
    batch.update(_db.doc('users/$uid'), {
      'walletBalance': FieldValue.increment(amount),
    });
    batch.set(_db.collection('users/$uid/walletTransactions').doc(), {
      'type': 'TOPUP',
      'amount': amount,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return wallet();
  });

  Future<WalletModel> redeemPoints(int points) => _call(() async {
    if (points < 10) {
      throw ApiException('محتاج 10 نقاط على الأقل', code: 'VALIDATION_ERROR');
    }
    final uid = _uid;
    final userRef = _db.doc('users/$uid');
    final amount = (points / 10 * 100).round() / 100;

    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final have = ((snap.data()?['loyaltyPoints'] as num?) ?? 0).toInt();
      if (have < points) {
        throw ApiException('نقاط الولاء مش كافية', code: 'INSUFFICIENT_POINTS');
      }
      tx.update(userRef, {
        'loyaltyPoints': FieldValue.increment(-points),
        'walletBalance': FieldValue.increment(amount),
      });
      tx.set(_db.collection('users/$uid/walletTransactions').doc(), {
        'type': 'TOPUP',
        'amount': amount,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
    return wallet();
  });
}
