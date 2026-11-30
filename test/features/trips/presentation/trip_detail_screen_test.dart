import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:tripmate/core/di/service_locator.dart';
import 'package:tripmate/core/state/app_providers.dart';
import 'package:tripmate/core/storage/local_database.dart';
import 'package:tripmate/core/storage/local_database_memory.dart';
import 'package:tripmate/features/trips/domain/packing_item.dart';
import 'package:tripmate/features/trips/domain/trip.dart';
import 'package:tripmate/features/trips/presentation/trip_detail_screen.dart';
import 'package:tripmate/features/trips/presentation/trips_provider.dart';

void main() {
  late TripsProvider trips;
  late Trip trip;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await getIt.reset();
    configureDependencies(firebaseEnabled: false);
    await getIt.unregister<LocalDatabase>();
    getIt.registerLazySingleton<LocalDatabase>(MemoryLocalDatabase.new);

    trip = Trip(
      id: 'trip-checklist-test',
      title: 'Kyoto trip',
      country: 'Japan',
      city: 'Kyoto',
      startDate: DateTime(2030, 4, 10),
      endDate: DateTime(2030, 4, 15),
      budget: 1000,
      coverId: 'kyoto',
      packingItems: const [
        PackingItem(
          id: 'existing-item',
          title: 'Passport',
          category: PackingCategory.documents,
          isDone: false,
          position: 0,
        ),
      ],
    );
    trips = getIt<TripsProvider>();
    await trips.addTrip(trip);
  });

  tearDown(() async {
    await getIt.reset();
    SharedPreferencesAsyncPlatform.instance = null;
  });

  testWidgets('adding a checklist item updates the trip without an error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [tripsStateProvider.overrideWith((ref) => trips)],
        child: MaterialApp(home: TripDetailScreen(trip: trip)),
      ),
    );
    await tester.pumpAndSettle();

    final checklistTab = find.widgetWithText(ChoiceChip, 'Checklist');
    await tester.ensureVisible(checklistTab);
    await tester.tap(checklistTab);
    await tester.pumpAndSettle();

    final addItemButton = find.widgetWithText(TextButton, 'Add item');
    await tester.ensureVisible(addItemButton);
    await tester.tap(addItemButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Water bottle');
    await tester.tap(find.widgetWithText(FilledButton, 'Add item'));
    await tester.pumpAndSettle();

    expect(
      trips.trips.single.packingItems.map((item) => item.title),
      contains('Water bottle'),
    );
    expect(tester.takeException(), isNull);
  });
}
