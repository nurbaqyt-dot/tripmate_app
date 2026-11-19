import '../../features/auth/data/models/local_account_model.dart';
import '../../features/places/domain/place.dart';
import '../../features/trips/domain/trip.dart';
import 'local_database.dart';

/// Browser preview keeps data for the current page session only.
LocalDatabase createLocalDatabase() => MemoryLocalDatabase();

class MemoryLocalDatabase implements LocalDatabase {
  final Map<String, Trip> _trips = {};
  final Map<String, Place> _favorites = {};
  final Map<String, List<Place>> _placesCache = {};
  final Map<String, LocalAccountModel> _accounts = {};

  @override
  Future<List<Trip>> getTrips() async =>
      _trips.values.toList()
        ..sort((a, b) => a.startDate.compareTo(b.startDate));

  @override
  Future<void> saveTrip(Trip trip) async => _trips[trip.id] = trip;

  @override
  Future<void> deleteTrip(String tripId) async => _trips.remove(tripId);

  @override
  Future<void> replaceTrips(List<Trip> trips) async {
    _trips
      ..clear()
      ..addEntries(trips.map((trip) => MapEntry(trip.id, trip)));
  }

  @override
  Future<List<Place>> getFavorites() async => _favorites.values.toList();

  @override
  Future<void> setFavorite(Place place, bool isFavorite) async {
    if (isFavorite) {
      _favorites[place.name] = place;
    } else {
      _favorites.remove(place.name);
    }
  }

  @override
  Future<List<Place>?> getCachedPlaces(String query) async =>
      _placesCache[query]?.toList();

  @override
  Future<void> cachePlaces(String query, List<Place> places) async {
    _placesCache[query] = List<Place>.of(places);
  }

  @override
  Future<LocalAccountModel?> findAccount(String email) async =>
      _accounts[email.toLowerCase()];

  @override
  Future<void> createAccount(LocalAccountModel account) async {
    _accounts[account.email.toLowerCase()] = account;
  }

  @override
  Future<void> close() async {}
}
