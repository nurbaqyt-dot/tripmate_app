import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/user_provider.dart';
import '../../features/places/presentation/places_provider.dart';
import '../../features/profile/presentation/settings_provider.dart';
import '../../features/trips/presentation/trips_provider.dart';
import '../di/service_locator.dart';
import 'account_session_coordinator.dart';

part 'app_providers.g.dart';

/// Shared account state. Riverpod owns and disposes the existing feature controller.
final userStateProvider = ChangeNotifierProvider<UserProvider>(
  (ref) => getIt<UserProvider>()..loadSession(),
);

/// Shared appearance and preference state.
final settingsStateProvider = ChangeNotifierProvider<SettingsProvider>(
  (ref) => getIt<SettingsProvider>()..load(),
);

/// Shared trip and checklist state.
final tripsStateProvider = ChangeNotifierProvider<TripsProvider>(
  (ref) => getIt<TripsProvider>()..loadTrips(),
);

/// Search and favorites state for the Explore screen.
final placesStateProvider = ChangeNotifierProvider<PlacesProvider>(
  (ref) => getIt<PlacesProvider>(),
);

/// Keeps account data in sync while auth screens are replaced by the app shell.
final accountSessionCoordinatorProvider = Provider<AccountSessionCoordinator>((
  ref,
) {
  final coordinator = AccountSessionCoordinator(
    users: ref.read(userStateProvider),
    trips: ref.read(tripsStateProvider),
    places: ref.read(placesStateProvider),
  )..start();
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

/// Simple Riverpod counter for demonstrating StateProvider in the state lab.
final riverpodCounterProvider = StateProvider<int>((ref) => 0);

/// StateNotifier example for course block 18.
final riverpodNotifierCounterProvider =
    StateNotifierProvider<RiverpodCounter, int>((ref) => RiverpodCounter());

/// Family + autoDispose example: derives packing progress for one trip.
final tripPackingProgressProvider = Provider.autoDispose.family<double, String>(
  (ref, tripId) {
    final trip = ref.watch(
      tripsStateProvider.select(
        (provider) =>
            provider.trips.where((item) => item.id == tripId).firstOrNull,
      ),
    );
    return trip?.packingProgress ?? 0;
  },
);

/// FutureProvider loading/error/value demonstration.
final riverpodFutureProvider = FutureProvider.autoDispose<String>((ref) async {
  await Future<void>.delayed(const Duration(milliseconds: 450));
  return 'FutureProvider loaded successfully';
});

/// StreamProvider emits small ticks to make stream lifecycle visible in the lab.
final riverpodStreamProvider = StreamProvider.autoDispose<int>(
  (ref) => Stream<int>.periodic(
    const Duration(seconds: 1),
    (index) => index + 1,
  ).take(4),
);

/// Small generated provider used by the About section and Riverpod lab.
@riverpod
String appVersion(Ref ref) => '1.0.0';

class RiverpodCounter extends StateNotifier<int> {
  RiverpodCounter() : super(0);

  void increment() => state++;
}
