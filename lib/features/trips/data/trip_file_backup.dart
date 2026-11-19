class TripFileBackup {
  const TripFileBackup({
    required this.name,
    required this.path,
    required this.modified,
  });

  final String name;
  final String path;
  final DateTime modified;
}
