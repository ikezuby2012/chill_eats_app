import 'package:equatable/equatable.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart_item.dart';


class Cart extends Equatable {
  final String? id;
  final String? restaurantId;
  final String? restaurantName;
  final List<CartItem> items;
  final String? promoCode;
  final CartSummary summary;

  const Cart({
    this.id,
    this.restaurantId,
    this.restaurantName,
    this.items = const [],
    this.promoCode,
    required this.summary,
  });

  bool get isEmpty => items.isEmpty;

  /// PRD rule: GET / always 200 — handle empty via this flag, never a 404
  static Cart empty() => const Cart(summary: CartSummary.zero());

  factory Cart.fromJson(Map<String, dynamic> json) {
    // 1. Safely parse and convert the incoming item array list
    final rawItems = json['items'] as List?;
    final List<CartItem> parsedItems = rawItems != null
        ? rawItems.map((itemJson) => CartItem.fromJson(itemJson as Map<String, dynamic>)).toList()
        : const [];

    // 2. Safely extract nested properties from RestaurantDto if included
    final restaurantData = json['restaurant'] as Map<String, dynamic>?;
    final nameFromRelation = restaurantData?['name'] as String?;

    // 3. Compute or extract the Cart Summary
    // If your backend doesn't send a calculated summary object down, we calculate it dynamically
    final computedSummary = json['summary'] != null
        ? CartSummary.fromJson(json['summary'] as Map<String, dynamic>)
        : CartSummary.calculateFromItems(parsedItems);

    return Cart(
      id: json['id'] as String?,
      restaurantId: json['restaurantId'] as String?,
      restaurantName: nameFromRelation ?? json['restaurantName'] as String?,
      items: parsedItems,
      promoCode: json['promoCode'] as String?,
      summary: computedSummary,
    );
  }

  @override
  List<Object?> get props => [id, restaurantId, items, promoCode, summary];
}

class CartSummary extends Equatable {
  final double subtotal;
  final double deliveryFee;
  final double promoDiscount;
  final double tax;
  final double total;
  final String? promoCode;
  final bool freeDelivery;
  final bool meetMinimumOrder;

  const CartSummary({
    required this.subtotal,
    required this.deliveryFee,
    required this.promoDiscount,
    required this.tax,
    required this.total,
    this.promoCode,
    required this.freeDelivery,
    required this.meetMinimumOrder,
  });

  const CartSummary.zero()
      : subtotal = 0,
        deliveryFee = 0,
        promoDiscount = 0,
        tax = 0,
        total = 0,
        promoCode = null,
        freeDelivery = false,
        meetMinimumOrder = false;

  factory CartSummary.fromJson(Map<String, dynamic> json) {
    return CartSummary(
      subtotal: (json['subtotal'] as num? ?? 0.0).toDouble(),
      deliveryFee: (json['deliveryFee'] as num? ?? 0.0).toDouble(),
      promoDiscount: (json['promoDiscount'] as num? ?? 0.0).toDouble(),
      tax: (json['tax'] as num? ?? 0.0).toDouble(),
      total: (json['total'] as num? ?? 0.0).toDouble(),
      promoCode: json['promoCode'] as String?,
      freeDelivery: json['freeDelivery'] as bool? ?? false,
      meetMinimumOrder: json['meetMinimumOrder'] as bool? ?? false,
    );
  }

  double get shortfallAmount {
    const min = 15.0;
    return subtotal < min ? min - subtotal : 0.0;
  }

  /// 🟢 NEW: Calculate locally from CartItem snapshots (Optimistic UI updates)
  factory CartSummary.calculateFromItems(
      List<CartItem> items, {
        double existingDiscount = 0.0,
        bool freeDelivery = false,
      }) {
    // 1. Sum up all items (unitPrice * quantity)
    final computedSubtotal = items.fold<double>(
      0.0,
          (sum, item) => sum + (item.unitPrice * item.quantity),
    );

    // 2. Business Rules constants (Keep these matching your backend settings)
    const baselineMinimum = 15.0;
    const taxRate = 0.08; // 8% local estimated tax
    final computedDeliveryFee = freeDelivery || computedSubtotal == 0
        ? 0.0
        : 3.99;

    // 3. Mathematical evaluations
    final computedTax = computedSubtotal * taxRate;
    final meetsMin = computedSubtotal >= baselineMinimum || computedSubtotal == 0;

    // 4. Calculate absolute total (Subtotal + Delivery + Tax - Promo)
    final calculatedTotal = (computedSubtotal + computedDeliveryFee + computedTax) - existingDiscount;

    return CartSummary(
      subtotal: computedSubtotal,
      deliveryFee: computedDeliveryFee,
      promoDiscount: existingDiscount,
      tax: computedTax,
      // Ensure total never dips below $0.0 due to a massive coupon
      total: calculatedTotal > 0 ? calculatedTotal : 0.0,
      promoCode: null,
      freeDelivery: freeDelivery,
      meetMinimumOrder: meetsMin,
    );
  }

  @override
  List<Object?> get props => [
    subtotal,
    deliveryFee,
    promoDiscount,
    tax,
    total,
    promoCode,
    freeDelivery,
    meetMinimumOrder,
  ];
}

/// Returned by the server on a cross-restaurant add (HTTP 409)
class CartConflict {
  final String message;
  final String existingRestaurantName;
  final bool clearCart;

  const CartConflict({
    required this.message,
    required this.existingRestaurantName,
    required this.clearCart,
  });
}
