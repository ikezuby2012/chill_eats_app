import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/features/auth/presentation/pages/country_picker_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/login_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/onboarding_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/otp_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/splash_page.dart';
import 'package:uber_eats/features/cart/presentation/pages/payment_page.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
import 'package:uber_eats/features/home/presentation/pages/home_page.dart';
import 'package:uber_eats/features/home/presentation/pages/restaurant_profile_page.dart';
import 'package:uber_eats/features/home/presentation/pages/tracking_page.dart';
import 'package:uber_eats/features/product/presentation/pages/product_detail_page.dart';

final appRouter = GoRouter(
  initialLocation: AppConstants.splashRoute,
  routes: [
    GoRoute(
      path: AppConstants.splashRoute,
      builder: (_, __) => const SplashPage(),
    ),
    GoRoute(
      path: AppConstants.onboardingRoute,
      builder: (_, __) => const OnboardingPage(),
    ),
    GoRoute(
      path: AppConstants.loginRoute,
      builder: (_, __) => const LoginPage(),
    ),
    GoRoute(path: AppConstants.otpRoute, builder: (_, __) => const OtpPage()),
    GoRoute(
      path: AppConstants.countryPickerRoute,
      builder: (_, __) => const CountryPickerPage(),
    ),
    GoRoute(path: AppConstants.homeRoute, builder: (_, __) => const HomePage()),
    GoRoute(
      path: AppConstants.restaurantRoute,
      builder: (_, state) {
        final r = state.extra as Restaurant?;
        return RestaurantProfilePage(restaurant: r);
      },
    ),
    GoRoute(
      path: AppConstants.productRoute,
      builder: (_, state) {
        final item = state.extra as FoodItem?;
        if (item == null) return const HomePage();
        return ProductDetailPage(item: item);
      },
    ),
    GoRoute(
      path: AppConstants.paymentRoute,
      builder: (_, __) => const PaymentPage(),
    ),
    GoRoute(
      path: AppConstants.trackingRoute,
      builder: (_, __) => const TrackingPage(),
    ),
  ],
);
