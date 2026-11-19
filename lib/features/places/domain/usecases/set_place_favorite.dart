import '../place.dart';
import '../places_repository.dart';

class SetPlaceFavorite {
  const SetPlaceFavorite(this._repository);

  final PlacesRepository _repository;

  Future<void> call(Place place, {required bool isFavorite}) {
    return _repository.setFavorite(place, isFavorite: isFavorite);
  }
}
