import '../trip.dart';
import '../trip_backup_repository.dart';

class ExportTripBackup {
  const ExportTripBackup(this._repository);

  final TripBackupRepository _repository;

  Future<String> call(List<Trip> trips) => _repository.exportTrips(trips);
}
