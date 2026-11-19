import '../places_repository.dart';
import '../places_search_result.dart';

class SearchPlaces {
  const SearchPlaces(this._repository);

  final PlacesRepository _repository;

  Future<PlacesSearchResult> call({
    required String query,
    required String region,
  }) {
    return _repository.search(query: query, region: region);
  }
}
