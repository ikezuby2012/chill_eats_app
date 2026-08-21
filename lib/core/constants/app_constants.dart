import 'package:uber_eats/env/env.dart';

class AppConstants {
  static const String appName = 'Chill Eats';

  // Routes
  static const String splashRoute = '/';
  static const String onboardingRoute = '/onboarding';
  static const String loginRoute = '/login';
  static const String otpRoute = '/otp';
  static const String countryPickerRoute = '/country-picker';
  static const String homeRoute = '/home';
  static const String productRoute = '/product';
  static const String cartRoute = '/cart';
  static const String paymentRoute = '/payment';
  static const String profileRoute = '/profile';
  static const String trackingRoute = '/tracking';
  static const String restaurantRoute = '/restaurant';
  static const String registerRoute = '/register-user';
  static const String browseRoute = '/browse';
  static const String addressSearch = '/address-search';

  // Google Maps - replace with your key
  static String googleMapsApiKey = Env.googleMapsApiKey; //'AIzaSyDRHieI1IZUgUDm6raxLlKHut8fCt45NIs';

  // Mock image URLs
  static const String burgerUrl =
      'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600';
  static const String pizzaUrl =
      'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600';
  static const String saladUrl =
      'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=600';
  static const String sushiUrl =
      'https://images.unsplash.com/photo-1562802378-063ec186a863?w=600';
  static const String braurstUrl =
      'https://images.unsplash.com/photo-1606851091851-e8c8c0fca5ba?w=600';
  static const String pestoUrl =
      'https://images.unsplash.com/photo-1473093226795-af9932fe5856?w=600';
  static const String caesarUrl =
      'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=600';
  static const String restaurant1Url =
      'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600';

  static const IsProduction = false;
  static const localUrl =
      "http://192.168.0.118:5000/api/v1"; //"http://10.10.10.209:5000/api/v1";  : 192.168.43.134 192.168.0.118:   192.168.43.134
  static const prodUrl = "";
  static const baseUrl = IsProduction ? prodUrl : localUrl;
  static const actualUrl = IsProduction ? "" : "http://192.168.0.118:5000";
}
