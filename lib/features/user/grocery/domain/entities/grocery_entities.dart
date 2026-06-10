import 'dart:ui';

import 'package:equatable/equatable.dart';

class GroceryStore extends Equatable {
  final String id;
  final String name;
  final String? logoUrl;
  final Color? brandColor;
  final String? deliveryTime;
  final String? deliveryFee;
  final bool isPopular;

  const GroceryStore({
    required this.id,
    required this.name,
    this.logoUrl,
    this.brandColor,
    this.deliveryTime,
    this.deliveryFee,
    this.isPopular = false,
  });

  @override List<Object?> get props => [id];
}

class GroceryCategory extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final List<GroceryProduct> products;

  const GroceryCategory({
    required this.id,
    required this.name,
    required this.emoji,
    this.products = const [],
  });

  @override List<Object?> get props => [id];
}

class GroceryProduct extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;
  final double pricePerUnit;   // e.g. 0.27
  final String unit;           // "pc", "lb", "oz"
  final double? pricePerGround;// price per lb/kg
  final String? packageDesc;   // "1 banana"
  final NutritionFacts? nutrition;
  final List<GroceryProduct> related;
  final bool isOrganic;

  const GroceryProduct({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.pricePerUnit,
    this.unit = 'ea',
    this.pricePerGround,
    this.packageDesc,
    this.nutrition,
    this.related = const [],
    this.isOrganic = false,
  });

  String get priceLabel => '₦${pricePerUnit.toStringAsFixed(2)}/${unit}';

  @override List<Object?> get props => [id];
}

class NutritionFacts extends Equatable {
  final String servingSize;
  final int calories;
  final Map<String, NutritionNutrient> nutrients; // name → (amount, dailyValue%)

  const NutritionFacts({
    required this.servingSize,
    required this.calories,
    required this.nutrients,
  });

  @override List<Object?> get props => [servingSize, calories];
}

class NutritionNutrient {
  final String amount;
  final String? dailyValue;
  const NutritionNutrient(this.amount, [this.dailyValue]);
}

class GroceryCartItem extends Equatable {
  final GroceryProduct product;
  final int quantity;
  final String? note;

  const GroceryCartItem({
    required this.product,
    this.quantity = 1,
    this.note,
  });

  double get lineTotal => product.pricePerUnit * quantity;

  GroceryCartItem copyWith({int? quantity, String? note}) =>
      GroceryCartItem(
        product:  product,
        quantity: quantity ?? this.quantity,
        note:     note     ?? this.note,
      );

  @override List<Object?> get props => [product.id, quantity];
}
