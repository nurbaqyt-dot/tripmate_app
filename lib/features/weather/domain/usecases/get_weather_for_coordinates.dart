import '../weather_coordinates.dart';
import '../weather_forecast.dart';
import '../weather_repository.dart';

class GetWeatherForCoordinates {
  const GetWeatherForCoordinates(this._repository);

  final WeatherRepository _repository;

  Future<WeatherForecast> call(WeatherCoordinates coordinates) {
    return _repository.getForCoordinates(coordinates);
  }
}
