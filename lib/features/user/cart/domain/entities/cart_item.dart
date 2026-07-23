import 'package:equatable/equatable.dart';
import 'package:uber_eats/features/user/cart/domain/entities/user_cart.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_item_dto.dart';

class CartItem extends Equatable {
  final String id;
  final String cartId;
  final UserCart? cart;
  final String? menuItemId;
  final MenuItemDto? menuItem;
  final int quantity;
  final double unitPrice;
  final String? notes;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;

  const CartItem({
    required this.id,
    required this.cartId,
    this.cart,
    this.menuItemId,
    this.menuItem,
    required this.quantity,
    required this.unitPrice,
    this.notes,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  double get lineTotal => unitPrice * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      cartId: json['cartId'] as String,
      cart: json['cart'] != null
          ? UserCart.fromJson(json['cart'] as Map<String, dynamic>)
          : null,
      menuItemId: json['menuItemId'] as String?,
      menuItem: json['menuItem'] != null
          ? MenuItemDto.fromJson(json['menuItem'] as Map<String, dynamic>)
          : null,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      createdBy: json['createdBy'] as String?,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      updatedBy: json['updatedBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cartId': cartId,
      'cart': cart?.toJson(),
      'menuItemId': menuItemId,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'notes': notes,
      'createdAt': createdAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedAt': updatedAt?.toIso8601String(),
      'updatedBy': updatedBy,
    };
  }

  @override
  List<Object?> get props => [id, menuItemId, quantity, notes];
}
