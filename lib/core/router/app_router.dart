import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/models/address_dto.dart';
import 'package:uber_eats/core/models/user_role.dart';
import 'package:uber_eats/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uber_eats/features/auth/presentation/pages/country_picker_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/login_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/onboarding_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/otp_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/register_page.dart';
import 'package:uber_eats/features/auth/presentation/pages/splash_page.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
import 'package:uber_eats/features/home/presentation/pages/basket_tab.dart';
import 'package:uber_eats/features/home/presentation/pages/home_page.dart';

// import 'package:uber_eats/features/cart/presentation/pages/payment_page.dart';
// import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
// import 'package:uber_eats/features/home/presentation/pages/home_page.dart';
// import 'package:uber_eats/features/home/presentation/pages/restaurant_profile_page.dart';
// import 'package:uber_eats/features/home/presentation/pages/tracking_page.dart';
import 'package:uber_eats/features/product/presentation/pages/product_detail_page.dart';
import 'package:uber_eats/features/user/cart/presentation/pages/cart_page.dart';
import 'package:uber_eats/features/user/checkout/presentation/pages/checkout_payment_method.dart';
import 'package:uber_eats/features/user/checkout/presentation/pages/payment_page.dart';
import 'package:uber_eats/features/user/grocery/presentation/pages/grocery_page.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/pages/address_search_page.dart';
import 'package:uber_eats/features/user/home/presentation/pages/create_new_address_page.dart';
import 'package:uber_eats/features/user/home/presentation/pages/favorites_page.dart';
import 'package:uber_eats/features/user/home/presentation/pages/restaurant_detail_page.dart';
import 'package:uber_eats/features/user/home/presentation/pages/restaurant_profile_page.dart';
import 'package:uber_eats/features/user/home/presentation/pages/user_home.dart';
import 'package:uber_eats/features/user/menuItem/presentation/bloc/menu_item_bloc.dart';
import 'package:uber_eats/features/user/menuItem/presentation/pages/menu_item_detail_page.dart';
import 'package:uber_eats/features/user/orders/presentation/pages/order_detail_page.dart';
import 'package:uber_eats/features/user/orders/presentation/pages/order_history_page.dart';
import 'package:uber_eats/features/user/orders/presentation/pages/order_tracking_page.dart';
import 'package:uber_eats/features/user/reviews/presentation/pages/review_page.dart';
import 'package:uber_eats/features/user/search/presentation/pages/search_page.dart';
import 'package:uber_eats/features/user/shell/customer_shell.dart';
import 'package:uber_eats/features/user/tracking/presentation/pages/tracking_page.dart';
import 'package:uber_eats/features/userprofile/presentation/pages/user_profile_page.dart';

GoRouter buildRouter(AuthBloc authBloc) {
  final notifier = _AuthBlocNotifier(authBloc);

  return GoRouter(
    initialLocation: AppConstants.splashRoute,
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = authBloc.state;
      final loc = state.matchedLocation;

      if (authState is AuthInitial) return AppConstants.splashRoute;
      if (authState is AuthLoading) return null;

      if (authState is Unauthenticated) {
        const publicRoutes = [
          AppConstants.splashRoute,
          AppConstants.loginRoute,
          AppConstants.otpRoute,
          AppConstants.registerRoute,
          AppConstants.countryPickerRoute,
          AppConstants.onboardingRoute,
        ];
        if (publicRoutes.contains(loc)) return null;
        return AppConstants.loginRoute;
      }

      if (authState is Authenticated) {
        // Bounce away from auth screens once logged in
        if (loc == AppConstants.splashRoute ||
            loc == AppConstants.loginRoute ||
            loc == AppConstants.otpRoute) {
          return authState.role.home;
        }
        // Role-based deep-route guard — wrong shell → home for role
        if (loc.startsWith('/rider') && authState.role != UserRole.rider)
          return authState.role.home;
        if (loc.startsWith('/owner') && authState.role != UserRole.owner)
          return authState.role.home;
        if (loc.startsWith('/admin') && authState.role != UserRole.admin)
          return authState.role.home;
        if ((loc == '/home' ||
                loc.startsWith('/cart') ||
                loc.startsWith('/track')) &&
            authState.role != UserRole.customer)
          return authState.role.home;
        return null;
      }
      return null;
    },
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
      GoRoute(
        path: AppConstants.registerRoute,
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(path: AppConstants.otpRoute, builder: (_, __) => const OtpPage()),
      GoRoute(
        path: AppConstants.countryPickerRoute,
        builder: (_, __) => const CountryPickerPage(),
      ),

      // ── Customer shell ───────────────────────────────────────────────────
      ShellRoute(
        builder: (_, state, child) =>
            CustomerShell(child: child, location: state.matchedLocation),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const UserHome()),
          //RestaurantListPage
          GoRoute(path: '/cart', builder: (_, __) => const CartPage()),
          GoRoute(path: '/orders', builder: (_, __) => const OrdersPage()),
          GoRoute(path: '/explore', builder: (_, __) => const GroceryPage()),
          GoRoute(path: '/browse', builder: (_, __) => const SearchPage()),

          /// const ExploreTab()
          GoRoute(
            path: '/notifications',
            builder: (_, __) => const _PlaceholderPage('Notifications'),
          ),
          GoRoute(
            path: '/orders/:id',
            builder: (_, s) =>
                OrderDetailPage(orderId: s.pathParameters['id']!),
            // CheckoutOrderScreen(),
          ),
          GoRoute(
            path: '/track/:id',
            builder: (_, s) => TrackingPage(orderId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: '/restaurant/:id',
            builder: (_, s) =>
                RestaurantDetailPage(restaurantId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: '/checkout/payment/:orderId',
            builder: (_, s) =>
                // PaymentPage(orderId: s.pathParameters['orderId']!),
                CreatePaymentScreen(orderId: s.pathParameters['orderId']!),
          ),
          GoRoute(
            path: '/review/:orderId',
            builder: (_, s) =>
                ReviewPage(orderId: s.pathParameters['orderId']!),
          ),
          GoRoute(
            path: '/track-order/:orderId',
            builder: (_, s) =>
                OrderTrackingPage(orderId: s.pathParameters['orderId']!),
          ),
          GoRoute(
            path: '/create-new-address/:placeId',
            builder: (_, s) =>
                CreateNewAddressPage(placeId: s.pathParameters['placeId']!),
          ),
          GoRoute(
            path: AppConstants.productRoute,
            builder: (_, state) {
              final item = state.extra as FoodItem?;
              if (item == null) return const HomePage();
              return ProductDetailPage(item: item);
            },
          ),
          GoRoute(path: '/basket', builder: (_, __) => const BasketTab()),
          GoRoute(
            path: AppConstants.addressSearch,
            builder: (_, __) => const AddressSearchPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const UserProfilePage(),
          ),
          GoRoute(
            path: '/restaurant-profile/:id',
            builder: (context, state) {
              final bloc = BlocProvider.of<RestaurantBloc>(context);
              bloc.add(LoadRestaurantDetail(state.pathParameters['id']!));
              return RestaurantProfilePage();
            },
          ),
          GoRoute(
            path: '/edit-address',
            builder: (context, state) {
              final addressPayload = state.extra as AddressDto;
              return CreateNewAddressPage(userAddress: addressPayload);
            },
          ),
          GoRoute(
            path: '/menu-item/:id',
            name: 'menu-item-detail',
            builder: (context, state) {
              final bloc = BlocProvider.of<MenuItemBloc>(context);
              // Add your event to the existing Bloc
              bloc.add(MenuItemSelectedEvent(state.pathParameters['id']!));
              return const MenuItemDetailPage();
            },
          ),
          GoRoute(
            path: '/favorites',
            builder: (_, __) => const FavouritesPage(),
          ),
        ],
      ),
    ],
  );
}

// final appRouter = GoRouter(
//   initialLocation: AppConstants.splashRoute,
//   routes: [
//     GoRoute(path: AppConstants.homeRoute, builder: (_, __) => const HomePage()),
//     GoRoute(
//       path: AppConstants.restaurantRoute,
//       builder: (_, state) {
//         final r = state.extra as Restaurant?;
//         return RestaurantProfilePage(restaurant: r);
//       },
//     ),
//     GoRoute(
//       path: AppConstants.productRoute,
//       builder: (_, state) {
//         final item = state.extra as FoodItem?;
//         if (item == null) return const HomePage();
//         return ProductDetailPage(item: item);
//       },
//     ),
//     GoRoute(
//       path: AppConstants.paymentRoute,
//       builder: (_, __) => const PaymentPage(),
//     ),
//     GoRoute(
//       path: AppConstants.trackingRoute,
//       builder: (_, __) => const TrackingPage(),
//     ),
//   ],
// );

class _AuthBlocNotifier extends ChangeNotifier {
  _AuthBlocNotifier(AuthBloc bloc) {
    bloc.stream.listen((_) => notifyListeners());
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String label;

  const _PlaceholderPage(this.label);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text(label, style: const TextStyle(fontSize: 20))),
  );
}
