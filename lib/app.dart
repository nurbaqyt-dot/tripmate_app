import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/storage/app_preferences.dart';
import 'core/storage/local_database.dart';
import 'core/routes/app_router.dart';
import 'core/state/load_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/local_auth_data_source.dart';
import 'features/auth/presentation/user_provider.dart';
import 'features/places/data/places_local_data_source.dart';
import 'features/profile/presentation/settings_provider.dart';
import 'features/trips/data/trips_local_data_source.dart';
import 'features/trips/presentation/trip_home_screen.dart';
import 'features/trips/presentation/trips_provider.dart';
import 'features/weather/presentation/weather_provider.dart';
import 'features/auth/presentation/auth_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';

class TripMateApp extends StatelessWidget {
  const TripMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppPreferences>(create: (_) => AppPreferences()),
        Provider<LocalDatabase>(
          create: (_) => createLocalDatabase(),
          dispose: (_, database) => database.close(),
        ),
        Provider<TripsLocalDataSource>(
          create: (context) =>
              TripsLocalDataSource(context.read<LocalDatabase>()),
        ),
        Provider<PlacesLocalDataSource>(
          create: (context) =>
              PlacesLocalDataSource(context.read<LocalDatabase>()),
        ),
        Provider<LocalAuthDataSource>(
          create: (context) =>
              LocalAuthDataSource(context.read<LocalDatabase>()),
        ),
        ChangeNotifierProvider<UserProvider>(
          create: (context) => UserProvider(
            preferences: context.read<AppPreferences>(),
            authDataSource: context.read<LocalAuthDataSource>(),
          )..loadSession(),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (context) =>
              SettingsProvider(context.read<AppPreferences>())..load(),
        ),
        ChangeNotifierProvider<TripsProvider>(
          create: (context) => TripsProvider(
            dataSource: context.read<TripsLocalDataSource>(),
            preferences: context.read<AppPreferences>(),
          )..loadTrips(),
        ),
        ChangeNotifierProvider<WeatherProvider>(
          create: (_) => WeatherProvider(),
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
