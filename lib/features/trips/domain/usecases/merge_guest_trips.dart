import '../trip.dart';
import '../trips_repository.dart';

/// Copies device trips into a signed-in account without overwriting cloud data.
class MergeGuestTrips {
  const MergeGuestTrips(this._repository);

  final TripsRepository _repository;

  Future<void> call(List<Trip> trips) => _repository.mergeGuestTrips(trips);
}
