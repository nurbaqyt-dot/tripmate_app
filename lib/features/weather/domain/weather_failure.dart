enum WeatherLocationAction { none, openAppSettings, openLocationSettings }

class WeatherFailure implements Exception {
  const WeatherFailure(
    this.message, {
    this.debugDetails,
    this.locationAction = WeatherLocationAction.none,
  });

  final String message;
  final String? debugDetails;
  final WeatherLocationAction locationAction;

  @override
  String toString() => message;
}
