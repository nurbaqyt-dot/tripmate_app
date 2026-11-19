import 'trip.dart';
import 'trip_backup.dart';

abstract interface class TripBackupRepository {
  Future<String> exportTrips(List<Trip> trips);

  Future<List<TripBackup>> listBackups();

  Future<List<Trip>> importTrips(String filePath);
}
