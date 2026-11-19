class TripBackup {
  const TripBackup({
    required this.name,
    required this.path,
    required this.modified,
  });

  final String name;
  final String path;
  final DateTime modified;
}
