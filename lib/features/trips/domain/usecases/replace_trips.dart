import '../trip.dart';
import '../trips_repository.dart';

class ReplaceTrips {
  const ReplaceTrips(this._repository);

  final TripsRepository _repository;

  Future<void> call(List<Trip> trips) => _repository.replaceTrips(trips);
}
