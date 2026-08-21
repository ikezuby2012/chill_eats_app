import 'package:hive_flutter/hive_flutter.dart';
import 'package:uber_eats/features/user/home/data/entities/favourite_meal.dart';
import 'package:uber_eats/features/user/home/data/entities/favourite_restaurant.dart';
import 'package:uber_eats/features/user/home/presentation/pages/favorites_page.dart';

class FavoritesService {
  static const restaurantBoxName = 'favourite_restaurants_box';
  static const mealBoxName = 'favourite_meals_box';

  Box<FavouriteRestaurant> get _restaurants =>
      Hive.box<FavouriteRestaurant>(restaurantBoxName);

  Box<FavouriteMeal> get _meals =>
      Hive.box<FavouriteMeal>(mealBoxName);

  // ---------------- RESTAURANTS ----------------

  bool isRestaurantFavorite(String restaurantId) {
    return _restaurants.containsKey(restaurantId);
  }

  Future<void> toggleRestaurant(
      FavouriteRestaurant restaurant,
      ) async {
    if (_restaurants.containsKey(restaurant.id)) {
      await _restaurants.delete(restaurant.id);
    } else {
      await _restaurants.put(restaurant.id, restaurant);
    }
  }

  List<FavouriteRestaurant> getRestaurants() {
    return _restaurants.values.toList();
  }

  // ---------------- MEALS ----------------

  bool isMealFavorite(String mealId) {
    return _meals.containsKey(mealId);
  }

  Future<void> toggleMeal(
      FavouriteMeal meal,
      ) async {
    if (_meals.containsKey(meal.id)) {
      await _meals.delete(meal.id);
    } else {
      await _meals.put(meal.id, meal);
    }
  }

  List<FavouriteMeal> getMeals() {
    return _meals.values.toList();
  }
}