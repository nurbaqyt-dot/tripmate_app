import '../weather_repository.dart';

class OpenWeatherLocationSettings {
  const OpenWeatherLocationSettings(this._repository);

  final WeatherRepository _repository;

  Future<void> openAppSettings() => _repository.openAppSettings();

  Future<void> openLocationSettings() => _repository.openLocationSettings();
}
