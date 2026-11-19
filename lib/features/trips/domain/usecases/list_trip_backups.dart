import '../trip_backup.dart';
import '../trip_backup_repository.dart';

class ListTripBackups {
  const ListTripBackups(this._repository);

  final TripBackupRepository _repository;

  Future<List<TripBackup>> call() => _repository.listBackups();
}
