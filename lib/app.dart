import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/user_provider.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/profile/presentation/settings_provider.dart';
import 'features/trips/presentation/trips_provider.dart';

class TripMateApp extends StatelessWidget {
  const TripMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProvider>(create: (_) => UserProvider()),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider<TripsProvider>(
          create: (_) => TripsProvider()..loadTrips(),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'TripMate',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.watch<SettingsProvider>().themeMode,
          home: const OnboardingScreen(),
          onGenerateRoute: AppRouter.generateRoute,
        ),
      ),
    );
  }
}
