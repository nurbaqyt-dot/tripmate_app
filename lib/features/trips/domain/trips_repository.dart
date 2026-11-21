import 'trip.dart';

abstract interface class TripsRepository {
  Future<List<Trip>> loadTrips();

  Future<void> saveTrip(Trip trip);

  Future<void> deleteTrip(String tripId);

  Future<void> replaceTrips(List<Trip> trips);

  Future<void> mergeGuestTrips(List<Trip> trips);
}
