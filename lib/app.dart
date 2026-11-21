import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routes/app_router.dart';
import 'core/state/app_providers.dart';
import 'core/state/load_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/trips/presentation/trip_home_screen.dart';

class TripMateApp extends ConsumerWidget {
  const TripMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(accountSessionCoordinatorProvider);
    final settings = ref.watch(settingsStateProvider);
    return MaterialApp(
      title: 'TripMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      home: const _StartupScreen(),
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}

class _StartupScreen extends ConsumerWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userStateProvider);
    final settings = ref.watch(settingsStateProvider);
    final trips = ref.watch(tripsStateProvider);

    if (!user.isLoaded ||
        !settings.isLoaded ||
        trips.state == LoadState.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!settings.hasCompletedOnboarding) return const OnboardingScreen();
    if (!user.hasSession) return const AuthScreen();
    return const TripHomeScreen();
  }
}
