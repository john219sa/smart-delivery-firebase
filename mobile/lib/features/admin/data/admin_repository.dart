import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/features/admin/data/admin_models.dart';

typedef AdminUsersQuery = ({String? role, String search});

class AdminRepository {
  AdminRepository(this._db);

  final FirebaseFirestore _db;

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

  double _toD(Object? v) =>
      v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);

  // ---------------------------------------------------------- الإحصائيات

  Future<AdminStats> stats() => _call(() async {
    final results = await Future.wait([
      _db.collection('users').get(),
      _db.collection('orders').get(),
      _db
          .collection('restaurants')
          .where('approvalStatus', isEqualTo: 'PENDING')
          .get(),
      _db
          .collection('driverProfiles')
          .where('approvalStatus', isEqualTo: 'PENDING')
          .get(),
    ]);
    final users = results[0].docs;
    final orders = results[1].docs;

    final roleCounts = <String, int>{};
    for (final u in users) {
      final role = '${u.data()['role']}';
      roleCounts[role] = (roleCounts[role] ?? 0) + 1;
    }

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    var today = 0;
    var delivered = 0;
    var revenue = 0.0;
    for (final o in orders) {
      final d = o.data();
      final ts = d['createdAt'];
      if (ts is Timestamp && !ts.toDate().isBefore(startOfDay)) today++;
      if (d['status'] == 'DELIVERED') {
        delivered++;
        revenue += _toD(d['total']);
      }
    }

    return AdminStats.fromJson({
      'users': [
        for (final e in roleCounts.entries) {'role': e.key, 'count': e.value},
      ],
      'orders': {
        'today': today,
        'total': orders.length,
        'delivered': delivered,
        'revenue': revenue,
      },
      'pendingApplications': {
        'restaurants': results[2].docs.length,
        'drivers': results[3].docs.length,
      },
    });
  });

  Future<List<AdminOrderRow>> recentOrders() => _call(() async {
    final snap = await _db.collection('orders').get();
    final list = snap.docs.map((d) {
      final data = d.data();
      return {
        ...data,
        'id': d.id,
        'createdAt': _iso(data['createdAt']),
        'customer': {'fullName': data['customerName']},
        'restaurant': {'name': data['restaurantName']},
      };
    }).toList();
    list.sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'));
    return list.take(6).map(AdminOrderRow.fromJson).toList();
  });

  // ---------------------------------------------------------- المستخدمين

  Future<List<AdminUser>> users(AdminUsersQuery q) => _call(() async {
    Query<Map<String, dynamic>> query = _db.collection('users');
    if (q.role != null) query = query.where('role', isEqualTo: q.role);
    final snap = await query.get();

    var list = snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();

    final s = q.search.trim().toLowerCase();
    if (s.isNotEmpty) {
      list = list.where((u) {
        return '${u['fullName']}'.toLowerCase().contains(s) ||
            '${u['email']}'.toLowerCase().contains(s) ||
            '${u['phone']}'.contains(s);
      }).toList();
    }
    list.sort((a, b) => '${a['fullName']}'.compareTo('${b['fullName']}'));
    return list.take(50).map(AdminUser.fromJson).toList();
  });

  Future<void> setUserActive(String id, bool active) => _call(() async {
    await _db.doc('users/$id').update({'isActive': active});
  });

  // ---------------------------------------------------------- الموافقات

  Future<List<PendingRestaurant>> pendingRestaurants() => _call(() async {
    final snap = await _db
        .collection('restaurants')
        .where('approvalStatus', isEqualTo: 'PENDING')
        .get();

    final ownerIds = snap.docs
        .map((d) => d.data()['ownerId'] as String)
        .toSet();
    final owners = <String, Map<String, dynamic>>{};
    for (final id in ownerIds) {
      final u = await _db.doc('users/$id').get();
      owners[id] = u.data() ?? {};
    }

    return snap.docs.map((d) {
      final data = d.data();
      return PendingRestaurant.fromJson({
        ...data,
        'id': d.id,
        'owner': {
          'fullName': owners[data['ownerId']]?['fullName'],
          'email': owners[data['ownerId']]?['email'],
          'phone': owners[data['ownerId']]?['phone'],
        },
        'category': {'nameAr': data['categoryNameAr']},
      });
    }).toList();
  });

  Future<List<PendingDriver>> pendingDrivers() => _call(() async {
    final snap = await _db
        .collection('driverProfiles')
        .where('approvalStatus', isEqualTo: 'PENDING')
        .get();

    final list = <PendingDriver>[];
    for (final d in snap.docs) {
      final u = await _db.doc('users/${d.id}').get();
      final user = u.data() ?? {};
      list.add(
        PendingDriver.fromJson({
          ...d.data(),
          'id': d.id,
          'user': {
            'fullName': user['fullName'],
            'email': user['email'],
            'phone': user['phone'],
          },
        }),
      );
    }
    return list;
  });

  Future<void> decide(String type, String id, String status) => _call(() async {
    if (status != 'APPROVED' && status != 'REJECTED') {
      throw ApiException('القرار غير صحيح', code: 'VALIDATION_ERROR');
    }
    final path = type == 'driver' ? 'driverProfiles/$id' : 'restaurants/$id';
    await _db.doc(path).update({'approvalStatus': status});
  });

  // ---------------------------------------------------------- التصنيفات

  Future<void> createCategory(String nameAr, String nameEn) => _call(() async {
    await _db.collection('categories').add({
      'nameAr': nameAr.trim(),
      'nameEn': nameEn.trim(),
      'iconUrl': null,
    });
  });

  Future<void> deleteCategory(String id) => _call(() async {
    final used = await _db
        .collection('restaurants')
        .where('categoryId', isEqualTo: id)
        .limit(1)
        .get();
    if (used.docs.isNotEmpty) {
      throw ApiException(
        'مينفعش تمسح تصنيف فيه مطاعم، انقل المطاعم الأول',
        code: 'CATEGORY_IN_USE',
      );
    }
    await _db.collection('categories').doc(id).delete();
  });

  // ---------------------------------------------------------- الكوبونات

  Future<List<CouponModel>> coupons() => _call(() async {
    final snap = await _db.collection('coupons').get();
    final list = snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
    list.sort((a, b) => '${a['code']}'.compareTo('${b['code']}'));
    return list.map(CouponModel.fromJson).toList();
  });

  Future<void> createCoupon({
    required String code,
    required String discountType,
    required double discountValue,
    required double minOrder,
  }) => _call(() async {
    final clean = code.trim().toUpperCase();
    final exists = await _db
        .collection('coupons')
        .where('code', isEqualTo: clean)
        .limit(1)
        .get();
    if (exists.docs.isNotEmpty) {
      throw ApiException('الكود ده موجود قبل كده', code: 'USER_EXISTS');
    }
    await _db.collection('coupons').add({
      'code': clean,
      'discountType': discountType,
      'discountValue': discountValue,
      'minOrder': minOrder,
      'expiresAt': null,
      'isActive': true,
      'restaurantId': null,
    });
  });

  Future<void> setCouponActive(String id, bool active) => _call(() async {
    await _db.collection('coupons').doc(id).update({'isActive': active});
  });

  // ---------------------------------------------------------- التذاكر

  Future<List<TicketModel>> tickets() => _call(() async {
    final snap = await _db.collection('supportTickets').get();
    final list = snap.docs.map((d) {
      final data = d.data();
      return {
        ...data,
        'id': d.id,
        'createdAt': _iso(data['createdAt']),
        'user': {'fullName': data['userName'], 'role': data['userRole']},
      };
    }).toList();
    list.sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'));
    return list.take(50).map(TicketModel.fromJson).toList();
  });

  Future<void> setTicketStatus(String id, String status) => _call(() async {
    await _db.collection('supportTickets').doc(id).update({'status': status});
  });
}
