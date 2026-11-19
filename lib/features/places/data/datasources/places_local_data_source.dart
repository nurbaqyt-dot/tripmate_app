import '../../../../core/storage/local_database.dart';
import '../../domain/place.dart';

class PlacesLocalDataSource {
  const PlacesLocalDataSource(this._database);

  final LocalDatabase _database;

  Future<List<Place>> getFavorites() => _database.getFavorites();

  Future<void> setFavorite(Place place, bool isFavorite) =>
      _database.setFavorite(place, isFavorite);

  Future<List<Place>?> getCachedPlaces(String query) =>
      _database.getCachedPlaces(query);

  Future<void> cachePlaces(String query, List<Place> places) =>
      _database.cachePlaces(query, places);
}
