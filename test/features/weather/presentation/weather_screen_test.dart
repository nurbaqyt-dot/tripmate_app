import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:tripmate/core/di/service_locator.dart';
import 'package:tripmate/core/routes/app_router.dart';
import 'package:tripmate/core/routes/app_routes.dart';
import 'package:tripmate/features/trips/domain/trip.dart';
import 'package:tripmate/features/trips/presentation/trip_detail_screen.dart';
import 'package:tripmate/features/weather/presentation/trip_weather_card.dart';

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await getIt.reset();
    configureDependencies(firebaseEnabled: false);
  });

  tearDown(() async {
    await getIt.reset();
    SharedPreferencesAsyncPlatform.instance = null;
  });

  testWidgets('Weather route provides WeatherCubit to the screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          initialRoute: AppRoutes.weather,
          onGenerateRoute: AppRouter.generateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Weather'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('trip Weather tab has a WeatherCubit provider', (tester) async {
    final trip = Trip(
      id: 'trip-1',
      title: 'Test trip',
      country: 'Japan',
      city: '',
      startDate: DateTime(2030, 4, 10),
      endDate: DateTime(2030, 4, 15),
      budget: 1000,
      coverId: 'kyoto',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.pushNamed<void>(
                context,
                AppRoutes.tripDetails,
                arguments: TripDetailsArguments(trip: trip),
              ),
              child: const Text('Open trip'),
            ),
          ),
          onGenerateRoute: AppRouter.generateRoute,
        ),
      ),
    );

    await tester.tap(find.text('Open trip'));
    await tester.pumpAndSettle();
    expect(find.byType(TripDetailScreen), findsOneWidget);

    final weatherTab = find.widgetWithText(ChoiceChip, 'Weather');
    await tester.ensureVisible(weatherTab);
    await tester.tap(weatherTab);
    await tester.pumpAndSettle();

    expect(find.byType(TripWeatherCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
