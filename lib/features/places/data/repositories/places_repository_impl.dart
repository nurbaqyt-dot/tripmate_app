import '../../domain/place.dart';
import '../../domain/places_failure.dart';
import '../../domain/places_repository.dart';
import '../../domain/places_search_result.dart';
import '../datasources/places_local_data_source.dart';
import '../datasources/places_remote_data_source.dart';
import '../datasources/firestore_favorites_remote_data_source.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  const PlacesRepositoryImpl({
    required PlacesRemoteDataSource remoteDataSource,
    required PlacesLocalDataSource localDataSource,
    this.favoritesRemoteDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final PlacesRemoteDataSource _remoteDataSource;
  final PlacesLocalDataSource _localDataSource;
  final FirestoreFavoritesRemoteDataSource? favoritesRemoteDataSource;

  @override
  Future<PlacesSearchResult> search({
    required String query,
    required String region,
  }) async {
    final cacheKey = query.trim().toLowerCase();
    try {
      final places = await _remoteDataSource.fetchPlaces(
        query: query,
        region: region,
      );
      try {
        await _localDataSource.cachePlaces(cacheKey, places);
      } on Object catch (_) {
        // A cache write should not hide a successful network response.
      }
      return PlacesSearchResult(
        places: places,
        usingSampleData: _remoteDataSource.usingSampleData,
      );
    } on PlacesRemoteException catch (error) {
      try {
        final cached = await _localDataSource.getCachedPlaces(cacheKey);
        if (cached != null) {
          return PlacesSearchResult(places: cached, usingSampleData: false);
        }
      } on Object catch (_) {
        // Preserve the API message if the cache is missing or invalid.
      }
      throw PlacesFailure(error.message, debugDetails: error.debugDetails);
    }
  }

  @override
  Future<List<Place>> getFavorites() {
    final remote = favoritesRemoteDataSource;
    if (remote?.hasSignedInUser == true) return remote!.getFavorites();
    return _localDataSource.getFavorites();
  }

  @override
  Future<void> setFavorite(Place place, {required bool isFavorite}) {
    final remote = favoritesRemoteDataSource;
    if (remote?.hasSignedInUser == true) {
      return remote!.setFavorite(place, isFavorite: isFavorite);
    }
    return _localDataSource.setFavorite(place, isFavorite);
  }
}
