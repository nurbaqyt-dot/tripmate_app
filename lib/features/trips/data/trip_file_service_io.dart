import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../domain/trip.dart';
import 'trip_file_backup.dart';

Future<String> exportTrips(List<Trip> trips) async {
  final documents = await getApplicationDocumentsDirectory();
  final now = DateTime.now();
  final stamp =
      '${now.year.toString().padLeft(4, '0')}'
      '${now.month.toString().padLeft(2, '0')}'
      '${now.day.toString().padLeft(2, '0')}-'
      '${now.hour.toString().padLeft(2, '0')}'
      '${now.minute.toString().padLeft(2, '0')}'
      '${now.second.toString().padLeft(2, '0')}'
      '${now.millisecond.toString().padLeft(3, '0')}';
  final file = File(path.join(documents.path, 'tripmate-trips-$stamp.json'));
  final content = {
    'schemaVersion': 1,
    'exportedAt': now.toIso8601String(),
    'trips': trips.map((trip) => trip.toJson()).toList(),
  };
  await file.writeAsString(const JsonEncoder.withIndent('  ').convert(content));
  return file.path;
}

Future<List<TripFileBackup>> listBackups() async {
  final documents = await getApplicationDocumentsDirectory();
  final files = <TripFileBackup>[];
  await for (final entity in documents.list()) {
    if (entity is! File) continue;
    final name = path.basename(entity.path);
    if (!name.endsWith('.json')) continue;
    files.add(
      TripFileBackup(
        name: name,
        path: entity.path,
        modified: await entity.lastModified(),
      ),
    );
  }
  files.sort((first, second) => second.modified.compareTo(first.modified));
  return files;
}

Future<List<Trip>> importTrips(String filePath) async {
  final content = await File(filePath).readAsString();
  final decoded = jsonDecode(content);
  final tripRows = decoded is List
      ? decoded
      : decoded is Map<String, dynamic>
      ? decoded['trips']
      : null;
  if (tripRows is! List) {
    throw const FormatException(
      'This file does not contain a TripMate backup.',
    );
  }

  try {
    return tripRows.map((row) {
      if (row is! Map<String, dynamic>) {
        throw const FormatException('A trip in this file is not valid.');
      }
      return Trip.fromJson(row);
    }).toList();
  } on Object catch (error) {
    throw FormatException('Could not read the TripMate backup: $error');
  }
}
