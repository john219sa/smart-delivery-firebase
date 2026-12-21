double _num(Object? v) =>
    v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.imageUrl,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String? imageUrl;

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
    id: j['id'] as String,
    nameAr: j['nameAr'] as String,
    nameEn: j['nameEn'] as String,
    imageUrl: j['imageUrl'] as String?,
  );
}

class RestaurantSummary {
  const RestaurantSummary({
    required this.id,
    required this.name,
    required this.isOpen,
    required this.ratingAvg,
    required this.deliveryFee,
    this.description,
    this.categoryEn,
    this.categoryAr,
    this.coverUrl,
  });

  final String id;
  final String name;
  final String? description;
  final bool isOpen;
  final double ratingAvg;
  final double deliveryFee;
  final String? categoryEn;
  final String? categoryAr;
  final String? coverUrl;

  factory RestaurantSummary.fromJson(Map<String, dynamic> j) {
    final category = j['category'] as Map<String, dynamic>?;
    return RestaurantSummary(
      id: j['id'] as String,
      name: j['name'] as String,
      description: j['description'] as String?,
      isOpen: (j['isOpen'] as bool?) ?? false,
      ratingAvg: _num(j['ratingAvg']),
      deliveryFee: _num(j['deliveryFee']),
      categoryEn: category?['nameEn'] as String?,
      categoryAr: category?['nameAr'] as String?,
      coverUrl: j['coverUrl'] as String?,
    );
  }
}

class ExtraModel {
  const ExtraModel({required this.id, required this.name, required this.price});

  final String id;
  final String name;
  final double price;

  factory ExtraModel.fromJson(Map<String, dynamic> j) => ExtraModel(
    id: j['id'] as String,
    name: j['name'] as String,
    price: _num(j['price']),
  );
}

class MenuItemModel {
  const MenuItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.isAvailable,
    required this.extras,
    this.description,
  });

  final String id;
  final String name;
  final String? description;
  final double price;
  final bool isAvailable;
  final List<ExtraModel> extras;

  factory MenuItemModel.fromJson(Map<String, dynamic> j) => MenuItemModel(
    id: j['id'] as String,
    name: j['name'] as String,
    description: j['description'] as String?,
    price: _num(j['price']),
    isAvailable: (j['isAvailable'] as bool?) ?? true,
    extras: ((j['extras'] as List?) ?? [])
        .map((e) => ExtraModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class MenuSectionModel {
  const MenuSectionModel({
    required this.id,
    required this.name,
    required this.items,
  });

  final String id;
  final String name;
  final List<MenuItemModel> items;

  factory MenuSectionModel.fromJson(Map<String, dynamic> j) => MenuSectionModel(
    id: j['id'] as String,
    name: j['name'] as String,
    items: ((j['items'] as List?) ?? [])
        .map((e) => MenuItemModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class AddressModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.street,
    required this.isDefault,
    this.lat,
    this.lng,
  });

  final String id;
  final String label;
  final String street;
  final bool isDefault;
  final double? lat;
  final double? lng;

  factory AddressModel.fromJson(Map<String, dynamic> j) => AddressModel(
    id: j['id'] as String,
    label: j['label'] as String,
    street: j['street'] as String,
    isDefault: (j['isDefault'] as bool?) ?? false,
    lat: j['lat'] is num ? (j['lat'] as num).toDouble() : null,
    lng: j['lng'] is num ? (j['lng'] as num).toDouble() : null,
  );
}

class CartLine {
  const CartLine({
    required this.item,
    required this.extras,
    required this.quantity,
  });

  final MenuItemModel item;
  final List<ExtraModel> extras;
  final int quantity;

  double get unitTotal => item.price + extras.fold(0.0, (s, e) => s + e.price);
  double get total => unitTotal * quantity;

  String get key {
    final ids = extras.map((e) => e.id).toList()..sort();
    return '${item.id}|${ids.join(',')}';
  }

  CartLine copyWith({int? quantity}) =>
      CartLine(item: item, extras: extras, quantity: quantity ?? this.quantity);
}

class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.restaurantName,
    required this.itemsCount,
  });

  final String id;
  final String status;
  final double total;
  final DateTime createdAt;
  final String restaurantName;
  final int itemsCount;

  factory OrderSummary.fromJson(Map<String, dynamic> j) => OrderSummary(
    id: j['id'] as String,
    status: j['status'] as String,
    total: _num(j['total']),
    createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
    restaurantName: (j['restaurant'] as Map<String, dynamic>)['name'] as String,
    itemsCount: ((j['_count'] as Map<String, dynamic>)['items'] as num).toInt(),
  );
}

class OrderLine {
  const OrderLine({
    required this.name,
    required this.quantity,
    required this.lineTotal,
    required this.extras,
  });

  final String name;
  final int quantity;
  final double lineTotal;
  final List<String> extras;

  factory OrderLine.fromJson(Map<String, dynamic> j) {
    final extras = (j['extras'] as List?) ?? [];
    final quantity = (j['quantity'] as num).toInt();
    final extrasTotal = extras.fold(
      0.0,
      (s, e) => s + _num((e as Map<String, dynamic>)['price']),
    );
    return OrderLine(
      name: (j['menuItem'] as Map<String, dynamic>)['name'] as String,
      quantity: quantity,
      lineTotal: (_num(j['unitPrice']) + extrasTotal) * quantity,
      extras: extras
          .map(
            (e) =>
                ((e as Map<String, dynamic>)['extra']
                        as Map<String, dynamic>)['name']
                    as String,
          )
          .toList(),
    );
  }
}

class OrderStep {
  const OrderStep({required this.status, required this.changedAt});

  final String status;
  final DateTime changedAt;

  factory OrderStep.fromJson(Map<String, dynamic> j) => OrderStep(
    status: j['status'] as String,
    changedAt: DateTime.parse(j['changedAt'] as String).toLocal(),
  );
}

class OrderDetails {
  const OrderDetails({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.createdAt,
    required this.restaurantName,
    required this.street,
    required this.items,
    required this.history,
    required this.reviewed,
    this.notes,
    this.driverName,
    this.driverPhone,
  });

  final String id;
  final String status;
  final String paymentMethod;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double total;
  final String? notes;
  final DateTime createdAt;
  final String restaurantName;
  final String street;
  final String? driverName;
  final String? driverPhone;
  final List<OrderLine> items;
  final List<OrderStep> history;
  final bool reviewed;

  factory OrderDetails.fromJson(Map<String, dynamic> j) {
    final driver = j['driver'] as Map<String, dynamic>?;
    return OrderDetails(
      id: j['id'] as String,
      status: j['status'] as String,
      paymentMethod: j['paymentMethod'] as String,
      subtotal: _num(j['subtotal']),
      deliveryFee: _num(j['deliveryFee']),
      discount: _num(j['discount']),
      total: _num(j['total']),
      notes: j['notes'] as String?,
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      restaurantName:
          (j['restaurant'] as Map<String, dynamic>)['name'] as String,
      street: (j['address'] as Map<String, dynamic>)['street'] as String,
      driverName: driver?['fullName'] as String?,
      driverPhone: driver?['phone'] as String?,
      items: (j['items'] as List)
          .map((e) => OrderLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      history: (j['statusHistory'] as List)
          .map((e) => OrderStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviewed: j['review'] != null,
    );
  }
}

class WalletModel {
  const WalletModel({required this.balance, required this.loyaltyPoints});

  final double balance;
  final int loyaltyPoints;

  factory WalletModel.fromJson(Map<String, dynamic> j) => WalletModel(
    balance: _num(j['balance']),
    loyaltyPoints: ((j['loyaltyPoints'] as num?) ?? 0).toInt(),
  );
}
