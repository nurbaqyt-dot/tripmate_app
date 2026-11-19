import '../trip.dart';
import '../trip_backup_repository.dart';

class ImportTripBackup {
  const ImportTripBackup(this._repository);

  final TripBackupRepository _repository;

  Future<List<Trip>> call(String filePath) => _repository.importTrips(filePath);
}
