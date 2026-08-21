import 'package:flutter/material.dart';
import 'package:uber_eats/features/user/home/data/entities/favourite_meal.dart';
import 'package:uber_eats/features/user/home/data/entities/favourite_restaurant.dart';
import 'package:uber_eats/features/user/home/data/service/favorite_service.dart';
import 'package:uber_eats/features/user/home/presentation/pages/favorites_page.dart';

class FavoritesController extends ChangeNotifier {
  final FavoritesService _service;

  FavoritesController(this._service);

  // Restaurants
  bool isRestaurantFavorite(String id) =>
      _service.isRestaurantFavorite(id);

  List<FavouriteRestaurant> get restaurants =>
      _service.getRestaurants();

  Future<void> toggleRestaurant(
      FavouriteRestaurant restaurant,
      ) async {
    await _service.toggleRestaurant(restaurant);
    notifyListeners();
  }

  // Meals
  bool isMealFavorite(String id) =>
      _service.isMealFavorite(id);

  List<FavouriteMeal> get meals =>
      _service.getMeals();

  Future<void> toggleMeal(
      FavouriteMeal meal,
      ) async {
    await _service.toggleMeal(meal);
    notifyListeners();
  }
}