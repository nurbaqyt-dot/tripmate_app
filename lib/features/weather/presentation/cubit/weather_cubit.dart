import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../domain/usecases/get_weather_for_city.dart';
import '../../domain/usecases/get_weather_for_current_location.dart';
import '../../domain/usecases/open_weather_location_settings.dart';
import '../../domain/weather_failure.dart';
import '../../domain/weather_forecast.dart';
import 'weather_cubit_state.dart';

class WeatherCubit extends Cubit<WeatherCubitState> {
  WeatherCubit({
    required GetWeatherForCity getWeatherForCity,
    required GetWeatherForCurrentLocation getWeatherForCurrentLocation,
    required OpenWeatherLocationSettings openLocationSettings,
  }) : _getWeatherForCity = getWeatherForCity,
       _getWeatherForCurrentLocation = getWeatherForCurrentLocation,
       _openLocationSettings = openLocationSettings,
       super(const WeatherCubitInitial());

  final GetWeatherForCity _getWeatherForCity;
  final GetWeatherForCurrentLocation _getWeatherForCurrentLocation;
  final OpenWeatherLocationSettings _openLocationSettings;
  Future<WeatherForecast> Function()? _lastRequest;
  String _lastLabel = 'Weather';
  int _requestId = 0;

  Future<void> loadCity(String city, {String country = ''}) async {
    final cleanCity = city.trim();
    if (cleanCity.isEmpty) {
      _requestId++;
      emit(const WeatherCubitEmpty());
      return;
    }
    await _load(
      cleanCity,
      () => _getWeatherForCity(cleanCity, country: country.trim()),
    );
  }

  Future<void> loadCurrentLocation() =>
      _load('Your location', _getWeatherForCurrentLocation);

  Future<void> _load(
    String label,
    Future<WeatherForecast> Function() request,
  ) async {
    _lastRequest = request;
    _lastLabel = label;
    final requestId = ++_requestId;
    emit(WeatherCubitLoading(label));
    try {
      final forecast = await request();
      if (isClosed || requestId != _requestId) return;
      emit(WeatherCubitLoaded(forecast));
    } on WeatherFailure catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(
        WeatherCubitError(
          error.message,
          debugDetails: error.debugDetails,
          locationAction: error.locationAction,
        ),
      );
    } on Object catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(
        WeatherCubitError(
          'Couldn’t load weather. Check your connection and try again.',
          debugDetails: kDebugMode ? error.toString() : null,
        ),
      );
    }
  }

  Future<void> retry() async {
    final request = _lastRequest;
    if (request == null) return;
    await _load(_lastLabel, request);
  }

  Future<void> openLocationSettings() async {
    final currentState = state;
    if (currentState is! WeatherCubitError) return;
    switch (currentState.locationAction) {
      case WeatherLocationAction.openAppSettings:
        await _openLocationSettings.openAppSettings();
      case WeatherLocationAction.openLocationSettings:
        await _openLocationSettings.openLocationSettings();
      case WeatherLocationAction.none:
        break;
    }
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
