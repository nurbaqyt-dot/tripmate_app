import '../trip.dart';
import '../trips_repository.dart';

class LoadTrips {
  const LoadTrips(this._repository);

  final TripsRepository _repository;

  Future<List<Trip>> call() => _repository.loadTrips();
}
