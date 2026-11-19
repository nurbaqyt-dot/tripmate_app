import '../weather_forecast.dart';
import '../weather_repository.dart';

class GetWeatherForCity {
  const GetWeatherForCity(this._repository);

  final WeatherRepository _repository;

  Future<WeatherForecast> call(String city, {String country = ''}) {
    return _repository.getForCity(city, country: country);
  }
}
