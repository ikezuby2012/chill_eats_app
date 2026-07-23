import 'package:equatable/equatable.dart';
import 'package:uber_eats/core/models/app_user.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart_item.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';

class UserCart extends Equatable {
  final String id;
  final String userId;
  final AppUser? user;
  final String restaurantId;
  final RestaurantDto? restaurant;
  final String? promoCode;
  final List<CartItem>? items;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;

  UserCart({
    required this.id,
    required this.userId,
    this.user,
    required this.restaurantId,
    this.restaurant,
    this.promoCode,
    this.items,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  bool get isEmpty => items?.isEmpty ?? true;

  // static UserCart empty() => const UserCart();

  factory UserCart.fromJson(Map<String, dynamic> json) {
    return UserCart(
      id: json['id'] as String,
      userId: json['userId'] as String,
      user: json['user'] != null
          ? AppUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      restaurantId: json['restaurantId'] as String,
      restaurant: json['restaurant'] != null
          ? RestaurantDto.fromJson(json['restaurant'] as Map<String, dynamic>)
          : null,
      promoCode: json['promoCode'] as String?,
      items: json['items'] != null
          ? (json['items'] as List)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      createdBy: json['createdBy'] as String?,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      updatedBy: json['updatedBy'] as String?
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'user': user?.toJson(),
      'restaurantId': restaurantId,
      'promoCode': promoCode,
      'items': items?.map((item) => item.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedAt': updatedAt?.toIso8601String(),
      'updatedBy': updatedBy
    };
  }

  @override
  List<Object?> get props => [id, userId, restaurantId, promoCode];
}