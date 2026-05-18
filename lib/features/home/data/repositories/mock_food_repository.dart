import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
import '../../../../core/constants/app_constants.dart';

class MockFoodRepository {
  static List<FoodItem> getFoodItems() => [
    const FoodItem(
      id: '1', name: 'Build your PIZZA (Large)',
      description: 'Customize your own pizza with fresh toppings, melted cheese, and our signature crust.',
      price: 34.75, imageUrl: AppConstants.pizzaUrl, rating: 4.7, calories: 680,
      prepTimeMin: 25, category: 'Pizzas',
    ),
    const FoodItem(
      id: '2', name: 'Small Cheese PIZZA',
      description: 'Personal-size pizza with extra melted cheese and tomato sauce.',
      price: 18.75, imageUrl: AppConstants.pizzaUrl, rating: 4.6, calories: 420,
      prepTimeMin: 20, category: 'Pizzas',
    ),
    const FoodItem(
      id: '3', name: 'Gluten Free Pesto',
      description: 'Light and flavorful gluten-free pasta with homemade basil pesto.',
      price: 28.75, imageUrl: AppConstants.pestoUrl, rating: 4.7, calories: 340,
      prepTimeMin: 15, category: 'Featured',
    ),
    const FoodItem(
      id: '4', name: 'Caesar Salad',
      description: 'Crispy romaine, parmesan shavings, garlic croutons, classic Caesar dressing.',
      price: 18.75, imageUrl: AppConstants.caesarUrl, rating: 4.7, calories: 210,
      prepTimeMin: 10, category: 'Featured',
    ),
    const FoodItem(
      id: '5', name: 'Nigiri Sushi',
      description: 'Fresh premium fish over seasoned rice, hand-pressed to perfection.',
      price: 25.00, imageUrl: AppConstants.sushiUrl, rating: 4.8, calories: 180,
      prepTimeMin: 15, category: 'Picked',
    ),
    const FoodItem(
      id: '6', name: 'Pan Grilled Bratwurst',
      description: 'Protein-packed grilled bratwurst with herbs and mustard dip.',
      price: 22.00, imageUrl: AppConstants.braurstUrl, rating: 4.5, calories: 520,
      prepTimeMin: 20, category: 'Best Choice',
    ),
    const FoodItem(
      id: '7', name: 'Melting Cheese Pizza',
      description: 'Our most popular pizza — layers of melted cheese on a crisp thin crust.',
      price: 11.88, imageUrl: AppConstants.pizzaUrl, rating: 4.9, calories: 580,
      prepTimeMin: 25, category: 'Pizzas',
    ),
  ];

  static List<Restaurant> getRestaurants() => [
    Restaurant(
      id: '1', name: 'Pizza Italiano',
      imageUrl: AppConstants.restaurant1Url, rating: 4.7, reviewCount: 660,
      deliveryTime: '10-25 min', deliveryFee: 'Free', distance: '0.1 mi',
      categories: ['Pizzas', 'Italian'], isUberOne: true,
      featuredItems: getFoodItems().where((f) => f.category == 'Pizzas').toList(),
    ),
  ];

  static List<String> getCategories() => ['Featured', 'Picked', 'Pizzas', 'Fasfoods'];

  static List<String> getSushiCategories() => ['All Type', 'Sashimi', 'Nigiri', 'Temaki', 'Maki'];

  static List<Country> getCountries() => const [
    Country(name: 'Australia', code: 'AU', flag: '🇦🇺', dialCode: '+785'),
    Country(name: 'Belize', code: 'BZ', flag: '🇧🇿', dialCode: '+501'),
    Country(name: 'Cameroon', code: 'CM', flag: '🇨🇲', dialCode: '+237'),
    Country(name: 'Canada', code: 'CA', flag: '🇨🇦', dialCode: '+1'),
    Country(name: 'Denmark', code: 'DK', flag: '🇩🇰', dialCode: '+45'),
    Country(name: 'Dominican Republic', code: 'DO', flag: '🇩🇴', dialCode: '+1'),
    Country(name: 'England', code: 'GB', flag: '🏴󠁧󠁢󠁥󠁮󠁧󠁿', dialCode: '+44'),
    Country(name: 'France', code: 'FR', flag: '🇫🇷', dialCode: '+33'),
    Country(name: 'Germany', code: 'DE', flag: '🇩🇪', dialCode: '+49'),
    Country(name: 'Hungary', code: 'HU', flag: '🇭🇺', dialCode: '+36'),
    Country(name: 'Nigeria', code: 'NG', flag: '🇳🇬', dialCode: '+234'),
    Country(name: 'United States', code: 'US', flag: '🇺🇸', dialCode: '+1'),
  ];
}
