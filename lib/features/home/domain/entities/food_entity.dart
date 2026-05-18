import 'package:equatable/equatable.dart';

class FoodItem extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final double rating;
  final int calories;
  final int prepTimeMin;
  final String category;
  final bool isAvailable;
  final String location;

  const FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.rating = 4.5,
    this.calories = 0,
    this.prepTimeMin = 20,
    this.category = 'Main',
    this.isAvailable = true,
    this.location = 'Naperville, Illinois',
  });

  @override
  List<Object?> get props => [id, name, price, imageUrl, rating];
}

class Restaurant extends Equatable {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String deliveryTime;
  final String deliveryFee;
  final String distance;
  final List<String> categories;
  final bool isUberOne;
  final List<FoodItem> featuredItems;
  final String location;

  const Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.rating = 4.5,
    this.reviewCount = 100,
    this.deliveryTime = '20-30 min',
    this.deliveryFee = 'Free',
    this.distance = '0.5 mi',
    this.categories = const [],
    this.isUberOne = false,
    this.featuredItems = const [],
    this.location = 'Naperville, Illinois',
  });

  @override
  List<Object?> get props => [id, name, imageUrl, rating];
}

class CartItem extends Equatable {
  final FoodItem foodItem;
  final int quantity;

  const CartItem({required this.foodItem, required this.quantity});

  double get totalPrice => foodItem.price * quantity;

  CartItem copyWith({FoodItem? foodItem, int? quantity}) =>
      CartItem(foodItem: foodItem ?? this.foodItem, quantity: quantity ?? this.quantity);

  @override
  List<Object?> get props => [foodItem, quantity];
}

class Country extends Equatable {
  final String name;
  final String code;
  final String flag;
  final String dialCode;

  const Country({required this.name, required this.code, required this.flag, required this.dialCode});

  @override
  List<Object?> get props => [code];
}
