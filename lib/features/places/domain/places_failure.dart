class PlacesFailure implements Exception {
  const PlacesFailure(this.message, {this.debugDetails});

  final String message;
  final String? debugDetails;

  @override
  String toString() => message;
}
