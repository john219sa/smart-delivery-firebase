double _n(Object? v) => v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);

class UserCount {
  const UserCount(this.role, this.count);

  final String role;
  final int count;
}

class AdminStats {
  const AdminStats({
    required this.users,
    required this.ordersToday,
    required this.ordersTotal,
    required this.delivered,
    required this.revenue,
    required this.pendingRestaurants,
    required this.pendingDrivers,
  });

  final List<UserCount> users;
  final int ordersToday;
  final int ordersTotal;
  final int delivered;
  final double revenue;
  final int pendingRestaurants;
  final int pendingDrivers;

  int get totalUsers => users.fold(0, (s, e) => s + e.count);
  int get pending => pendingRestaurants + pendingDrivers;

  factory AdminStats.fromJson(Map<String, dynamic> j) {
    final orders = j['orders'] as Map<String, dynamic>;
    final pending = j['pendingApplications'] as Map<String, dynamic>;
    return AdminStats(
      users: (j['users'] as List)
          .map((e) => UserCount((e as Map<String, dynamic>)['role'] as String, (e['count'] as num).toInt()))
          .toList(),
      ordersToday: (orders['today'] as num).toInt(),
      ordersTotal: (orders['total'] as num).toInt(),
      delivered: (orders['delivered'] as num).toInt(),
      revenue: _n(orders['revenue']),
      pendingRestaurants: (pending['restaurants'] as num).toInt(),
      pendingDrivers: (pending['drivers'] as num).toInt(),
    );
  }
}

class AdminUser {
  const AdminUser({
    required this.id,
    required this.role,
    required this.fullName,
    required this.email,
    required this.isActive,
    this.phone,
  });

  final String id;
  final String role;
  final String fullName;
  final String email;
  final String? phone;
  final bool isActive;

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        id: j['id'] as String,
        role: j['role'] as String,
        fullName: j['fullName'] as String,
        email: j['email'] as String,
        phone: j['phone'] as String?,
        isActive: (j['isActive'] as bool?) ?? true,
      );
}

class PendingRestaurant {
  const PendingRestaurant({
    required this.id,
    required this.name,
    required this.deliveryFee,
    required this.ownerName,
    required this.ownerEmail,
    this.description,
    this.ownerPhone,
    this.categoryAr,
  });

  final String id;
  final String name;
  final String? description;
  final double deliveryFee;
  final String ownerName;
  final String ownerEmail;
  final String? ownerPhone;
  final String? categoryAr;

  factory PendingRestaurant.fromJson(Map<String, dynamic> j) {
    final owner = (j['owner'] as Map<String, dynamic>?) ?? const {};
    final category = j['category'] as Map<String, dynamic>?;
    return PendingRestaurant(
      id: j['id'] as String,
      name: j['name'] as String,
      description: j['description'] as String?,
      deliveryFee: _n(j['deliveryFee']),
      ownerName: (owner['fullName'] as String?) ?? '',
      ownerEmail: (owner['email'] as String?) ?? '',
      ownerPhone: owner['phone'] as String?,
      categoryAr: category?['nameAr'] as String?,
    );
  }
}

class PendingDriver {
  const PendingDriver({
    required this.id,
    required this.vehicleType,
    required this.plateNumber,
    required this.license,
    required this.nationalId,
    required this.name,
    required this.email,
    this.phone,
  });

  final String id;
  final String vehicleType;
  final String plateNumber;
  final String license;
  final String nationalId;
  final String name;
  final String email;
  final String? phone;

  factory PendingDriver.fromJson(Map<String, dynamic> j) {
    final user = (j['user'] as Map<String, dynamic>?) ?? const {};
    return PendingDriver(
      id: j['id'] as String,
      vehicleType: j['vehicleType'] as String,
      plateNumber: j['plateNumber'] as String,
      license: (j['licenseUrl'] as String?) ?? '',
      nationalId: (j['nationalIdUrl'] as String?) ?? '',
      name: (user['fullName'] as String?) ?? '',
      email: (user['email'] as String?) ?? '',
      phone: user['phone'] as String?,
    );
  }
}

class AdminOrderRow {
  const AdminOrderRow({
    required this.id,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.customerName,
    required this.restaurantName,
  });

  final String id;
  final String status;
  final double total;
  final DateTime createdAt;
  final String customerName;
  final String restaurantName;

  factory AdminOrderRow.fromJson(Map<String, dynamic> j) => AdminOrderRow(
        id: j['id'] as String,
        status: j['status'] as String,
        total: _n(j['total']),
        createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
        customerName: ((j['customer'] as Map<String, dynamic>?)?['fullName'] as String?) ?? 'عميل',
        restaurantName: ((j['restaurant'] as Map<String, dynamic>?)?['name'] as String?) ?? '',
      );
}

class CouponModel {
  const CouponModel({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.minOrder,
    required this.isActive,
  });

  final String id;
  final String code;
  final String discountType;
  final double discountValue;
  final double minOrder;
  final bool isActive;

  String get discountLabel => discountType == 'PERCENT'
      ? 'خصم ${discountValue.toStringAsFixed(discountValue % 1 == 0 ? 0 : 1)}%'
      : 'خصم ${discountValue.toStringAsFixed(discountValue % 1 == 0 ? 0 : 2)} ج.م';

  factory CouponModel.fromJson(Map<String, dynamic> j) => CouponModel(
        id: j['id'] as String,
        code: j['code'] as String,
        discountType: j['discountType'] as String,
        discountValue: _n(j['discountValue']),
        minOrder: _n(j['minOrder']),
        isActive: (j['isActive'] as bool?) ?? true,
      );
}

class TicketModel {
  const TicketModel({
    required this.id,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.userName,
    required this.userRole,
  });

  final String id;
  final String subject;
  final String message;
  final String status;
  final DateTime createdAt;
  final String userName;
  final String userRole;

  factory TicketModel.fromJson(Map<String, dynamic> j) {
    final user = (j['user'] as Map<String, dynamic>?) ?? const {};
    return TicketModel(
      id: j['id'] as String,
      subject: j['subject'] as String,
      message: j['message'] as String,
      status: j['status'] as String,
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      userName: (user['fullName'] as String?) ?? '',
      userRole: (user['role'] as String?) ?? '',
    );
  }
}