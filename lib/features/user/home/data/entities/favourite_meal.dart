import 'package:hive/hive.dart';

part 'favourite_meal.g.dart';

@HiveType(typeId: 1)
class FavouriteMeal extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String restaurantName;

  @HiveField(3)
  final String? imageUrl;

  @HiveField(4)
  final double price;

  @HiveField(5)
  final double originalPrice;

  @HiveField(6)
  final double rating;

  FavouriteMeal({
    required this.id,
    required this.name,
    required this.restaurantName,
    this.imageUrl,
    required this.price,
    required this.originalPrice,
    required this.rating,
  });
}