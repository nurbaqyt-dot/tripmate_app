import '../domain/trip.dart';
import '../domain/trip_backup.dart';

Future<String> exportTrips(List<Trip> trips) async {
  throw UnsupportedError('JSON file backup is available in the mobile app.');
}

Future<List<TripBackup>> listBackups() async => const [];

Future<List<Trip>> importTrips(String filePath) async {
  throw UnsupportedError('JSON file import is available in the mobile app.');
}
