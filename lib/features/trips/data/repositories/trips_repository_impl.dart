import '../../../../core/storage/app_preferences.dart';
import '../../../../data/seed_data.dart';
import '../../domain/trip.dart';
import '../../domain/trips_repository.dart';
import '../datasources/firestore_trips_remote_data_source.dart';
import '../datasources/trips_local_data_source.dart';

class TripsRepositoryImpl implements TripsRepository {
  const TripsRepositoryImpl({
    required TripsLocalDataSource localDataSource,
    required AppPreferences preferences,
    this.remoteDataSource,
  }) : _localDataSource = localDataSource,
       _preferences = preferences;

  final TripsLocalDataSource _localDataSource;
  final AppPreferences _preferences;
  final FirestoreTripsRemoteDataSource? remoteDataSource;

  @override
  Future<List<Trip>> loadTrips() async {
    final remote = remoteDataSource;
    if (remote?.hasSignedInUser == true) return remote!.loadTrips();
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
  Future<void> saveTrip(Trip trip) {
    final remote = remoteDataSource;
    if (remote?.hasSignedInUser == true) return remote!.saveTrip(trip);
    return _localDataSource.saveTrip(trip);
  }

  @override
  Future<void> deleteTrip(String tripId) {
    final remote = remoteDataSource;
    if (remote?.hasSignedInUser == true) return remote!.deleteTrip(tripId);
    return _localDataSource.deleteTrip(tripId);
  }

  @override
  Future<void> replaceTrips(List<Trip> trips) {
    final remote = remoteDataSource;
    if (remote?.hasSignedInUser == true) return remote!.replaceTrips(trips);
    return _localDataSource.replaceTrips(trips);
  }

  @override
  Future<void> mergeGuestTrips(List<Trip> trips) async {
    final remote = remoteDataSource;
    if (remote?.hasSignedInUser != true) return;
    final cloudTrips = await remote!.loadTrips();
    final cloudIds = cloudTrips.map((trip) => trip.id).toSet();
    for (final trip in trips.where((trip) => !cloudIds.contains(trip.id))) {
      await remote.saveTrip(trip);
    }
  }
}
