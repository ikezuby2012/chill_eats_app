import 'package:uber_eats/features/user/home/data/domain/category_dto.dart';

import '../../../home/data/domain/restaurant_model.dart';

class MenuItemDto {
  final String id;
  final String restaurantId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String? imageUrl;
  final int? calories;
  final int prepTimeMin;
  final bool isAvailable;
  final bool isPopular;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final CategoryDto? category;
  final RestaurantDto? restaurant;

  MenuItemDto({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    this.imageUrl,
    this.calories,
    required this.prepTimeMin,
    required this.isAvailable,
    required this.isPopular,
    required this.sortOrder,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.restaurant,
  });

  // Computed properties (like C# properties)
  double get effectivePrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  String get prepTimeDisplay => prepTimeMin < 60
      ? '$prepTimeMin min'
      : '${prepTimeMin ~/ 60}h ${prepTimeMin % 60}m';

  factory MenuItemDto.fromJson(Map<String, dynamic> json) {
    return MenuItemDto(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String,
      categoryId: json['categoryId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice'] as num).toDouble()
          : null,
      imageUrl: json['imageUrl'] as String?,
      calories: json['calories'] as int?,
      prepTimeMin: json['prepTimeMin'] as int,
      isAvailable: json['isAvailable'] as bool,
      isPopular: json['isPopular'] as bool,
      sortOrder: json['sortOrder'] as int,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      category: json['category'] != null
          ? CategoryDto.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      restaurant: json['restaurant'] != null
          ? RestaurantDto.fromJson(json['restaurant'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'imageUrl': imageUrl,
      'calories': calories,
      'prepTimeMin': prepTimeMin,
      'isAvailable': isAvailable,
      'isPopular': isPopular,
      'sortOrder': sortOrder,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'category': category?.toJson()
    };
  }
}