import 'place.dart';
import 'places_search_result.dart';

abstract interface class PlacesRepository {
  Future<PlacesSearchResult> search({
    required String query,
    required String region,
  });

  Future<List<Place>> getFavorites();

  Future<void> setFavorite(Place place, {required bool isFavorite});
}
