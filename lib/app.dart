import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/routes/app_router.dart';
import 'core/state/load_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/user_provider.dart';
import 'features/profile/presentation/settings_provider.dart';
import 'features/trips/presentation/trip_home_screen.dart';
import 'features/trips/presentation/trips_provider.dart';
import 'features/weather/presentation/cubit/weather_cubit.dart';
import 'features/auth/presentation/auth_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';

class TripMateApp extends StatelessWidget {
  const TripMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WeatherCubit>(
      create: (_) => getIt<WeatherCubit>(),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<UserProvider>(
            create: (_) => getIt<UserProvider>()..loadSession(),
          ),
          ChangeNotifierProvider<SettingsProvider>(
            create: (_) => getIt<SettingsProvider>()..load(),
          ),
          ChangeNotifierProvider<TripsProvider>(
            create: (_) => getIt<TripsProvider>()..loadTrips(),
          ),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            title: 'TripMate',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: context.watch<SettingsProvider>().themeMode,
            home: const _StartupScreen(),
            onGenerateRoute: AppRouter.generateRoute,
          ),
        ),
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return Consumer3<UserProvider, SettingsProvider, TripsProvider>(
      builder: (context, user, settings, trips, _) {
        if (!user.isLoaded ||
            !settings.isLoaded ||
            trips.state == LoadState.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!settings.hasCompletedOnboarding) {
          return const OnboardingScreen();
        }
        if (!user.hasSession) return const AuthScreen();
        return const TripHomeScreen();
      },
    );
  }
}
