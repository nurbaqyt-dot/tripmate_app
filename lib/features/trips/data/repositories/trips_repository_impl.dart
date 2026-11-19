import '../../../../core/storage/app_preferences.dart';
import '../../../../data/seed_data.dart';
import '../../domain/trip.dart';
import '../../domain/trips_repository.dart';
import '../datasources/trips_local_data_source.dart';

class TripsRepositoryImpl implements TripsRepository {
  const TripsRepositoryImpl({
    required TripsLocalDataSource localDataSource,
    required AppPreferences preferences,
  }) : _localDataSource = localDataSource,
       _preferences = preferences;

  final TripsLocalDataSource _localDataSource;
  final AppPreferences _preferences;

  @override
  Future<List<Trip>> loadTrips() async {
    final wasSeeded = await _preferences.getSeedTripsLoaded();
    var trips = await _localDataSource.getTrips();
    if (!wasSeeded) {
      if (trips.isEmpty) {
        await _localDataSource.replaceTrips(SeedData.trips);
        trips = await _localDataSource.getTrips();
      }
      await _preferences.setSeedTripsLoaded();
    }
    return trips;
  }

  @override
  Future<void> saveTrip(Trip trip) => _localDataSource.saveTrip(trip);

  @override
  Future<void> deleteTrip(String tripId) => _localDataSource.deleteTrip(tripId);

  @override
  Future<void> replaceTrips(List<Trip> trips) {
    return _localDataSource.replaceTrips(trips);
  }
}
