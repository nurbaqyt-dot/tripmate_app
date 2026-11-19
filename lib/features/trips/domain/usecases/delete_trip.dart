import '../trips_repository.dart';

class DeleteTrip {
  const DeleteTrip(this._repository);

  final TripsRepository _repository;

  Future<void> call(String tripId) => _repository.deleteTrip(tripId);
}
