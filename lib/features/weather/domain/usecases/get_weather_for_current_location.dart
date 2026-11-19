import '../weather_forecast.dart';
import '../weather_repository.dart';

class GetWeatherForCurrentLocation {
  const GetWeatherForCurrentLocation(this._repository);

  final WeatherRepository _repository;

  Future<WeatherForecast> call() => _repository.getForCurrentLocation();
}
