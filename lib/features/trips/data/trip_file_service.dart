import '../domain/trip.dart';
import '../domain/trip_backup.dart';
import '../domain/trip_backup_repository.dart';
import 'trip_file_service_memory.dart'
    if (dart.library.io) 'trip_file_service_io.dart'
    as platform;

class TripFileService implements TripBackupRepository {
  @override
  Future<String> exportTrips(List<Trip> trips) => platform.exportTrips(trips);

  @override
  Future<List<TripBackup>> listBackups() => platform.listBackups();

  @override
  Future<List<Trip>> importTrips(String filePath) =>
      platform.importTrips(filePath);
}
