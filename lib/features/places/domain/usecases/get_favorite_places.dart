import '../place.dart';
import '../places_repository.dart';

class GetFavoritePlaces {
  const GetFavoritePlaces(this._repository);

  final PlacesRepository _repository;

  Future<List<Place>> call() => _repository.getFavorites();
}
