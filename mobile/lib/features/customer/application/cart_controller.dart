import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';

class CartState {
  const CartState({
    this.restaurant,
    this.lines = const [],
    this.couponCode,
    this.discount = 0,
  });

  final RestaurantSummary? restaurant;
  final List<CartLine> lines;
  final String? couponCode;
  final double discount;

  bool get isEmpty => lines.isEmpty;
  int get count => lines.fold(0, (s, l) => s + l.quantity);
  double get subtotal => lines.fold(0.0, (s, l) => s + l.total);
  double get deliveryFee => restaurant?.deliveryFee ?? 0;
  double get total => math.max(0.0, subtotal + deliveryFee - discount);
}

class CartController extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  // Changing the cart always resets the coupon, so the discount stays correct
  void add(RestaurantSummary restaurant, CartLine line) {
    final lines = state.restaurant?.id == restaurant.id ? [...state.lines] : <CartLine>[];
    final index = lines.indexWhere((l) => l.key == line.key);
    if (index >= 0) {
      lines[index] = lines[index].copyWith(quantity: lines[index].quantity + line.quantity);
    } else {
      lines.add(line);
    }
    state = CartState(restaurant: restaurant, lines: lines);
  }

  void setQuantity(String key, int quantity) {
    final lines = [...state.lines];
    final index = lines.indexWhere((l) => l.key == key);
    if (index < 0) return;
    if (quantity <= 0) {
      lines.removeAt(index);
    } else {
      lines[index] = lines[index].copyWith(quantity: quantity);
    }
    state = lines.isEmpty ? const CartState() : CartState(restaurant: state.restaurant, lines: lines);
  }

  void applyCoupon(String code, double discount) {
    state = CartState(
      restaurant: state.restaurant,
      lines: state.lines,
      couponCode: code,
      discount: discount,
    );
  }

  void clear() => state = const CartState();
}

final cartProvider = NotifierProvider<CartController, CartState>(CartController.new);