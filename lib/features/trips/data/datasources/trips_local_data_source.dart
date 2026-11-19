import '../../../../core/storage/local_database.dart';
import '../../domain/trip.dart';

class TripsLocalDataSource {
  const TripsLocalDataSource(this._database);

  final LocalDatabase _database;

  Future<List<Trip>> getTrips() => _database.getTrips();
  Future<void> saveTrip(Trip trip) => _database.saveTrip(trip);
  Future<void> deleteTrip(String tripId) => _database.deleteTrip(tripId);
  Future<void> replaceTrips(List<Trip> trips) => _database.replaceTrips(trips);
}
