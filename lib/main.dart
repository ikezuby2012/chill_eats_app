import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:uber_eats/core/router/app_router.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/theme/theme_bloc.dart';
import 'package:uber_eats/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uber_eats/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:uber_eats/features/home/presentation/bloc/home_bloc.dart';

final _sl = GetIt.instance;

void setupDi() {
  _sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeBloc()),
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => HomeBloc()),
        BlocProvider(create: (_) => CartBloc()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) => MaterialApp.router(
          title: 'Uber Eats',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeState.themeMode,
          routerConfig: appRouter,
        ),
      ),
    );
  }
}

