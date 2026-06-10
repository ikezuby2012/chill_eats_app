import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/router/app_router.dart';
import 'package:uber_eats/core/theme/theme_bloc.dart';
import 'package:uber_eats/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uber_eats/features/user/cart/domain/repositories/cart_repository.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_bloc.dart';
import 'package:uber_eats/features/user/grocery/presentation/bloc/grocery_bloc.dart';
import 'package:uber_eats/features/user/home/data/repositories/restaurant_repository.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';
import 'package:uber_eats/features/user/search/presentation/bloc/search_bloc.dart';
import 'package:uber_eats/features/userprofile/presentation/bloc/user_profile_bloc.dart';

import 'features/user/cart/domain/implementation/cart_implementation.dart';

final _sl = GetIt.instance;

void setupDi() {
  _sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  _sl.registerLazySingleton<ApiClient>(
    () => ApiClient(storage: _sl<FlutterSecureStorage>()),
  );
  _sl.registerLazySingleton<ThemeBloc>(
    () => ThemeBloc(storage: _sl<FlutterSecureStorage>()),
  );
  _sl.registerLazySingleton<RestaurantRepository>(
    () => RestaurantRepository(_sl<ApiClient>()),
  );
  _sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(_sl<ApiClient>()),
  );
  _sl.registerFactory<AuthBloc>(
    () => AuthBloc(api: _sl<ApiClient>(), storage: _sl<FlutterSecureStorage>()),
  );
  _sl.registerFactory<RestaurantBloc>(
    () => RestaurantBloc(_sl<RestaurantRepository>()),
  );
  _sl.registerFactory<CartBloc>(() => CartBloc(repo: _sl<CartRepository>()));
  _sl.registerFactory<UserHomeBloc>(() => UserHomeBloc());
  _sl.registerFactory<GroceryBloc>(() => GroceryBloc());
  _sl.registerFactory<SearchBloc>(() => SearchBloc());
  _sl.registerFactory<UserProfileBloc>(() => UserProfileBloc());
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupDi();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthBloc _authBloc;
  late final ThemeBloc _themeBloc;
  late final CartBloc _cartBloc;
  late final UserHomeBloc _userHomeBloc;
  late final GroceryBloc _groceryBloc;
  late final SearchBloc _searchBloc;
  late final UserProfileBloc _userProfileBloc;

  @override
  void initState() {
    super.initState();
    _authBloc = _sl<AuthBloc>()..add(AppStarted());
    _cartBloc = _sl<CartBloc>();
    _themeBloc = _sl<ThemeBloc>()..add(ThemeLoaded());
    _userHomeBloc = _sl<UserHomeBloc>();
    _groceryBloc = _sl<GroceryBloc>();
    _searchBloc = _sl<SearchBloc>();
    _userProfileBloc = _sl<UserProfileBloc>();
  }

  @override
  void dispose() {
    _authBloc.close();
    _themeBloc.close();
    _userHomeBloc.close();
    _groceryBloc.close();
    _searchBloc.close();
    _userProfileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AuthBloc is top-level; role-specific BLoCs are provided by their shells
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _themeBloc),
        BlocProvider.value(value: _cartBloc),
        // RestaurantBloc always active so search state persists across nav
        // BlocProvider(create: (_) => _sl<RestaurantBloc>()),
        BlocProvider.value(value: _userHomeBloc),
        BlocProvider.value(value: _groceryBloc),
        BlocProvider.value(value: _searchBloc),
        BlocProvider.value(value: _userProfileBloc),
      ],
      child: Builder(
        builder: (ctx) {
          final router = buildRouter(_authBloc);
          return MaterialApp.router(
            title: 'Chill Eats',
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            themeMode: ThemeMode.dark,
            routerConfig: router,
            builder: (context, child) {
              return BlocListener<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is Unauthenticated && state.message != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message!),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: child,
              );
            },
          );
        },
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF111111)
          : const Color(0xFFF8F8F8),
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: brightness,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
      useMaterial3: true,
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return MultiBlocProvider(
  //     providers: [
  //       BlocProvider(create: (_) => ThemeBloc()),
  //       BlocProvider(create: (_) => AuthBloc()),
  //       BlocProvider(create: (_) => HomeBloc()),
  //       BlocProvider(create: (_) => CartBloc()),
  //     ],
  //     child: BlocBuilder<ThemeBloc, ThemeState>(
  //       builder: (context, themeState) => MaterialApp.router(
  //         title: 'Chill Eats',
  //         debugShowCheckedModeBanner: false,
  //         theme: AppTheme.lightTheme,
  //         darkTheme: AppTheme.darkTheme,
  //         themeMode: themeState.themeMode,
  //         routerConfig: appRouter,
  //       ),
  //     ),
  //   );
  // }
}
