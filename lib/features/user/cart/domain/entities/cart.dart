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
  final double discount;
  final double tax;
  final double total;
  final bool meetsMinimumOrder;   // PRD: disable checkout when false
  final double? minimumOrderAmount;
  final double? shortfallAmount;  // how much more to order — shown in UI

  const CartSummary({
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.tax,
    required this.total,
    required this.meetsMinimumOrder,
    this.minimumOrderAmount,
    this.shortfallAmount,
  });

  const CartSummary.zero()
      : subtotal = 0,
        deliveryFee = 0,
        discount = 0,
        tax = 0,
        total = 0,
        meetsMinimumOrder = false,
        minimumOrderAmount = null,
        shortfallAmount = null;

  factory CartSummary.fromJson(Map<String, dynamic> json) {
    final parsedSubtotal = (json['subtotal'] as num? ?? 0.0).toDouble();
    final meetsMin = json['meetMinimumOrder'] as bool? ?? true;
    const baselineMinimum = 15.0;

    final computedShortfall = !meetsMin && parsedSubtotal < baselineMinimum
        ? baselineMinimum - parsedSubtotal
        : 0.0;

    return CartSummary(
      subtotal: parsedSubtotal,
      deliveryFee: (json['deliveryFee'] as num? ?? 0.0).toDouble(),
      discount: (json['promoDiscount'] as num? ?? 0.0).toDouble(),
      tax: (json['tax'] as num? ?? 0.0).toDouble(),
      total: (json['total'] as num? ?? 0.0).toDouble(),
      meetsMinimumOrder: meetsMin,
      minimumOrderAmount: baselineMinimum,
      shortfallAmount: computedShortfall > 0 ? computedShortfall : null,
    );
  }

  /// 🟢 NEW: Calculate locally from CartItem snapshots (Optimistic UI updates)
  factory CartSummary.calculateFromItems(List<CartItem> items, {double existingDiscount = 0.0}) {
    // 1. Sum up all items (unitPrice * quantity) using fold
    final computedSubtotal = items.fold<double>(
      0.0,
          (sum, item) => sum + (item.unitPrice * item.quantity),
    );

    // 2. Business Rules constants (Keep these matching your backend settings)
    const baselineMinimum = 15.0;
    const taxRate = 0.08; // 8% local estimated tax
    final computedDeliveryFee = computedSubtotal > 0 ? 3.99 : 0.0;

    // 3. Mathematical evaluations
    final computedTax = computedSubtotal * taxRate;
    final meetsMin = computedSubtotal >= baselineMinimum || computedSubtotal == 0;
    final computedShortfall = !meetsMin ? baselineMinimum - computedSubtotal : 0.0;

    // 4. Calculate absolute total (Subtotal + Delivery + Tax - Promo)
    final calculatedTotal = (computedSubtotal + computedDeliveryFee + computedTax) - existingDiscount;

    return CartSummary(
      subtotal: computedSubtotal,
      deliveryFee: computedDeliveryFee,
      discount: existingDiscount,
      tax: computedTax,
      // Ensure total never dips below $0.0 due to a massive coupon
      total: calculatedTotal > 0 ? calculatedTotal : 0.0,
      meetsMinimumOrder: meetsMin,
      minimumOrderAmount: baselineMinimum,
      shortfallAmount: computedShortfall > 0 ? computedShortfall : null,
    );
  }

  @override
  List<Object?> get props => [subtotal, deliveryFee, discount, tax, total, meetsMinimumOrder];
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
