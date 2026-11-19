import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../data/weather_api_service.dart';
import 'weather_cubit_state.dart';

class WeatherCubit extends Cubit<WeatherCubitState> {
  WeatherCubit({WeatherApiService? service})
    : _service = service ?? WeatherApiService(),
      _ownsService = service == null,
      super(const WeatherCubitInitial());

  final WeatherApiService _service;
  final bool _ownsService;
  String _lastCity = '';
  String _lastCountry = '';
  int _requestId = 0;

  Future<void> loadCity(String city, {String country = ''}) async {
    final cleanCity = city.trim();
    if (cleanCity.isEmpty) {
      _requestId++;
      emit(const WeatherCubitEmpty());
      return;
    }

    _lastCity = cleanCity;
    _lastCountry = country.trim();
    final requestId = ++_requestId;
    emit(WeatherCubitLoading(cleanCity));
    try {
      final forecast = await _service.fetchByCity(
        cleanCity,
        country: _lastCountry,
      );
      if (isClosed || requestId != _requestId) return;
      emit(WeatherCubitLoaded(forecast));
    } on WeatherApiException catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(WeatherCubitError(error.message, debugDetails: error.debugDetails));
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

  Future<void> retry() => loadCity(_lastCity, country: _lastCountry);

  @override
  Future<void> close() {
    _requestId++;
    if (_ownsService) _service.dispose();
    return super.close();
  }
}
