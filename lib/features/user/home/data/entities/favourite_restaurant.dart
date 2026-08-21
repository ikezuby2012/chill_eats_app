import 'package:hive/hive.dart';

part 'favourite_restaurant.g.dart';

@HiveType(typeId: 2)
class FavouriteRestaurant extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String cuisine;

  @HiveField(3)
  final String? imageUrl;

  @HiveField(4)
  final String? logoUrl;

  @HiveField(5)
  final double rating;

  @HiveField(6)
  final String deliveryTime;

  @HiveField(7)
  final String deliveryFee;

  @HiveField(8)
  final String distance;

  @HiveField(9)
  final bool isOpen;

  FavouriteRestaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    this.imageUrl,
    this.logoUrl,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.distance,
    this.isOpen = true,
  });
}