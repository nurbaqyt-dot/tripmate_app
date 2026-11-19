import '../domain/trip.dart';
import 'trip_file_backup.dart';

Future<String> exportTrips(List<Trip> trips) async {
  throw UnsupportedError('JSON file backup is available in the mobile app.');
}

Future<List<TripFileBackup>> listBackups() async => const [];

Future<List<Trip>> importTrips(String filePath) async {
  throw UnsupportedError('JSON file import is available in the mobile app.');
}
