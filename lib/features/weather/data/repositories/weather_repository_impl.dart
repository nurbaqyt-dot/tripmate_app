import '../../domain/weather_coordinates.dart';
import '../../domain/weather_failure.dart';
import '../../domain/weather_forecast.dart';
import '../../domain/weather_repository.dart';
import '../datasources/weather_location_data_source.dart';
import '../datasources/weather_remote_data_source.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl({
    required WeatherRemoteDataSource remoteDataSource,
    required WeatherLocationDataSource locationDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _locationDataSource = locationDataSource;

  final WeatherRemoteDataSource _remoteDataSource;
  final WeatherLocationDataSource _locationDataSource;

  @override
  Future<WeatherForecast> getForCity(String city, {String country = ''}) async {
    try {
      return await _remoteDataSource.fetchByCity(city, country: country);
    } on WeatherRemoteException catch (error) {
      throw WeatherFailure(error.message, debugDetails: error.debugDetails);
    }
  }

  @override
  Future<WeatherForecast> getForCoordinates(
    WeatherCoordinates coordinates,
  ) async {
    try {
      return await _remoteDataSource.fetchByCoordinates(
        latitude: coordinates.latitude,
        longitude: coordinates.longitude,
      );
    } on WeatherRemoteException catch (error) {
      throw WeatherFailure(error.message, debugDetails: error.debugDetails);
    }
  }

  @override
  Future<WeatherForecast> getForCurrentLocation() async {
    final coordinates = await _locationDataSource.getCurrentCoordinates();
    return getForCoordinates(coordinates);
  }

  @override
  Future<void> openAppSettings() => _locationDataSource.openAppSettings();

  @override
  Future<void> openLocationSettings() =>
      _locationDataSource.openLocationSettings();
}
