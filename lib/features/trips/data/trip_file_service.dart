import '../domain/trip.dart';
import 'trip_file_backup.dart';
import 'trip_file_service_memory.dart'
    if (dart.library.io) 'trip_file_service_io.dart'
    as platform;

class TripFileService {
  Future<String> exportTrips(List<Trip> trips) => platform.exportTrips(trips);

  Future<List<TripFileBackup>> listBackups() => platform.listBackups();

  Future<List<Trip>> importTrips(String filePath) =>
      platform.importTrips(filePath);
}
