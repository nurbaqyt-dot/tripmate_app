import 'weather_coordinates.dart';
import 'weather_forecast.dart';

abstract interface class WeatherRepository {
  Future<WeatherForecast> getForCity(String city, {String country = ''});

  Future<WeatherForecast> getForCoordinates(WeatherCoordinates coordinates);

  Future<WeatherForecast> getForCurrentLocation();

  Future<void> openAppSettings();

  Future<void> openLocationSettings();
}
