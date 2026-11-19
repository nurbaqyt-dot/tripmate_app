import '../trip.dart';
import '../trips_repository.dart';

class SaveTrip {
  const SaveTrip(this._repository);

  final TripsRepository _repository;

  Future<void> call(Trip trip) => _repository.saveTrip(trip);
}
