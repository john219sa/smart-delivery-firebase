import 'package:smart_delivery/features/customer/data/customer_models.dart';

double _n(Object? v) => v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);

class OwnerRestaurant {
  const OwnerRestaurant({
    required this.id,
    required this.name,
    required this.isOpen,
    required this.approvalStatus,
    required this.ratingAvg,
  });

  final String id;
  final String name;
  final bool isOpen;
  final String approvalStatus;
  final double ratingAvg;

  factory OwnerRestaurant.fromJson(Map<String, dynamic> j) => OwnerRestaurant(
        id: j['id'] as String,
        name: j['name'] as String,
        isOpen: (j['isOpen'] as bool?) ?? false,
        approvalStatus: j['approvalStatus'] as String,
        ratingAvg: _n(j['ratingAvg']),
      );
}

class OwnerOrderSummary {
  const OwnerOrderSummary({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.total,
    required this.createdAt,
    required this.customerName,
    required this.itemsCount,
    this.customerPhone,
  });

  final String id;
  final String status;
  final String paymentMethod;
  final double total;
  final DateTime createdAt;
  final String customerName;
  final String? customerPhone;
  final int itemsCount;

  factory OwnerOrderSummary.fromJson(Map<String, dynamic> j) {
    final customer = j['customer'] as Map<String, dynamic>?;
    return OwnerOrderSummary(
      id: j['id'] as String,
      status: j['status'] as String,
      paymentMethod: j['paymentMethod'] as String,
      total: _n(j['total']),
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      customerName: (customer?['fullName'] as String?) ?? 'عميل',
      customerPhone: customer?['phone'] as String?,
      itemsCount: ((j['_count'] as Map<String, dynamic>)['items'] as num).toInt(),
    );
  }
}

class OwnerOrderDetails {
  const OwnerOrderDetails({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.createdAt,
    required this.customerName,
    required this.street,
    required this.items,
    this.notes,
    this.customerPhone,
  });

  final String id;
  final String status;
  final String paymentMethod;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String? notes;
  final DateTime createdAt;
  final String customerName;
  final String? customerPhone;
  final String street;
  final List<OrderLine> items;

  factory OwnerOrderDetails.fromJson(Map<String, dynamic> j) {
    final customer = j['customer'] as Map<String, dynamic>?;
    return OwnerOrderDetails(
      id: j['id'] as String,
      status: j['status'] as String,
      paymentMethod: j['paymentMethod'] as String,
      subtotal: _n(j['subtotal']),
      deliveryFee: _n(j['deliveryFee']),
      total: _n(j['total']),
      notes: j['notes'] as String?,
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      customerName: (customer?['fullName'] as String?) ?? 'عميل',
      customerPhone: customer?['phone'] as String?,
      street: (j['address'] as Map<String, dynamic>)['street'] as String,
      items: (j['items'] as List).map((e) => OrderLine.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class StatCount {
  const StatCount({required this.status, required this.count});

  final String status;
  final int count;
}

class OwnerStats {
  const OwnerStats({required this.byStatus, required this.delivered, required this.revenue});

  final List<StatCount> byStatus;
  final int delivered;
  final double revenue;

  int get totalOrders => byStatus.fold(0, (s, e) => s + e.count);

  factory OwnerStats.fromJson(Map<String, dynamic> j) {
    final today = j['today'] as Map<String, dynamic>;
    return OwnerStats(
      byStatus: (today['ordersByStatus'] as List)
          .map((e) => StatCount(
                status: (e as Map<String, dynamic>)['status'] as String,
                count: (e['count'] as num).toInt(),
              ))
          .toList(),
      delivered: (today['deliveredOrders'] as num).toInt(),
      revenue: _n(today['revenue']),
    );
  }
}

class ReviewItem {
  const ReviewItem({
    required this.restaurant,
    required this.rating,
    required this.createdAt,
    required this.customerName,
    this.comment,
  });

  final String restaurant;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final String customerName;

  factory ReviewItem.fromJson(Map<String, dynamic> j) => ReviewItem(
        restaurant: j['restaurant'] as String,
        rating: (j['rating'] as num).toInt(),
        comment: j['comment'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
        customerName: j['customerName'] as String,
      );
}

class DriverProfileModel {
  const DriverProfileModel({
    required this.approvalStatus,
    required this.isOnline,
    required this.vehicleType,
    required this.plateNumber,
    required this.ratingAvg,
    required this.deliveries,
    required this.fullName,
    required this.phone,
  });

  final String approvalStatus;
  final bool isOnline;
  final String vehicleType;
  final String plateNumber;
  final double ratingAvg;
  final int deliveries;
  final String fullName;
  final String phone;

  factory DriverProfileModel.fromJson(Map<String, dynamic> j) {
    final user = (j['user'] as Map<String, dynamic>?) ?? const {};
    return DriverProfileModel(
      approvalStatus: j['approvalStatus'] as String,
      isOnline: (j['isOnline'] as bool?) ?? false,
      vehicleType: j['vehicleType'] as String,
      plateNumber: j['plateNumber'] as String,
      ratingAvg: _n(j['ratingAvg']),
      deliveries: ((j['deliveries'] as num?) ?? 0).toInt(),
      fullName: (user['fullName'] as String?) ?? '',
      phone: (user['phone'] as String?) ?? '',
    );
  }
}

class DriverLine {
  const DriverLine({required this.name, required this.quantity});

  final String name;
  final int quantity;
}

class DriverOrder {
  const DriverOrder({
    required this.id,
    required this.status,
    required this.total,
    required this.deliveryFee,
    required this.paymentMethod,
    required this.restaurantName,
    required this.street,
    required this.customerName,
    required this.customerId,
    required this.items,
    this.customerPhone,
    this.notes,
  });

  final String id;
  final String status;
  final double total;
  final double deliveryFee;
  final String paymentMethod;
  final String restaurantName;
  final String street;
  final String customerName;
  final String customerId;
  final String? customerPhone;
  final String? notes;
  final List<DriverLine> items;

  factory DriverOrder.fromJson(Map<String, dynamic> j) {
    final customer = j['customer'] as Map<String, dynamic>?;
    return DriverOrder(
      id: j['id'] as String,
      status: j['status'] as String,
      total: _n(j['total']),
      deliveryFee: _n(j['deliveryFee']),
      paymentMethod: j['paymentMethod'] as String,
      restaurantName: (j['restaurant'] as Map<String, dynamic>)['name'] as String,
      street: (j['address'] as Map<String, dynamic>)['street'] as String,
      customerName: (customer?['fullName'] as String?) ?? 'عميل',
      customerId: (j['customerId'] as String?) ?? '',
      customerPhone: customer?['phone'] as String?,
      notes: j['notes'] as String?,
      items: (j['items'] as List)
          .map((e) => DriverLine(
                name: ((e as Map<String, dynamic>)['menuItem'] as Map<String, dynamic>)['name'] as String,
                quantity: (e['quantity'] as num).toInt(),
              ))
          .toList(),
    );
  }
}

class WalletTx {
  const WalletTx({required this.type, required this.amount, required this.createdAt});

  final String type;
  final double amount;
  final DateTime createdAt;

  factory WalletTx.fromJson(Map<String, dynamic> j) => WalletTx(
        type: j['type'] as String,
        amount: _n(j['amount']),
        createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      );
}

class EarningsModel {
  const EarningsModel({
    required this.balance,
    required this.total,
    required this.today,
    required this.transactions,
  });

  final double balance;
  final double total;
  final double today;
  final List<WalletTx> transactions;

  factory EarningsModel.fromJson(Map<String, dynamic> j) => EarningsModel(
        balance: _n(j['balance']),
        total: _n(j['total']),
        today: _n(j['today']),
        transactions: ((j['transactions'] as List?) ?? [])
            .map((e) => WalletTx.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}