import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/state/load_state.dart';
import '../data/weather_api_service.dart';
import '../domain/weather_forecast.dart';

enum WeatherLocationAction { none, openAppSettings, openLocationSettings }

class WeatherProvider extends ChangeNotifier {
  WeatherProvider({WeatherApiService? service})
    : _service = service ?? WeatherApiService(),
      _ownsService = service == null;

  final WeatherApiService _service;
  final bool _ownsService;

  WeatherForecast? _forecast;
  LoadState _state = LoadState.empty;
  String? _errorMessage;
  String? _debugDetails;
  WeatherLocationAction _locationAction = WeatherLocationAction.none;
  Future<void> Function()? _retryRequest;
  int _requestId = 0;

  WeatherForecast? get forecast => _forecast;
  LoadState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get debugDetails => _debugDetails;
  WeatherLocationAction get locationAction => _locationAction;

  Future<void> loadForCity(String city, {String country = ''}) async {
    if (city.trim().isEmpty) {
      _setError('Enter a city to search for its weather.');
      return;
    }
    await _load(() => _service.fetchByCity(city, country: country));
  }

  Future<void> loadCurrentLocation() async {
    _retryRequest = loadCurrentLocation;
    final requestId = ++_requestId;
    _beginLoading();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _setError(
          'Turn on location services to get weather near you.',
          action: WeatherLocationAction.openLocationSettings,
          requestId: requestId,
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        _setError(
          'Location access is blocked. Allow it in your device settings.',
          action: WeatherLocationAction.openAppSettings,
          requestId: requestId,
        );
        return;
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        _setError(
          'Location permission was not granted. You can search for a city instead.',
          requestId: requestId,
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (requestId != _requestId) return;
      _retryRequest = () => _load(
        () => _service.fetchByCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
      await _load(
        () => _service.fetchByCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } on TimeoutException {
      _setError(
        'We couldn’t get your location in time. Try again or search for a city.',
        requestId: requestId,
      );
    } on LocationServiceDisabledException {
      _setError(
        'Turn on location services to get weather near you.',
        action: WeatherLocationAction.openLocationSettings,
        requestId: requestId,
      );
    } on PermissionDeniedException {
      _setError(
        'Location permission was not granted. You can search for a city instead.',
        requestId: requestId,
      );
    } on Object catch (error) {
      _setError(
        kIsWeb
            ? 'Location is unavailable in this browser. Search for a city instead.'
            : 'We couldn’t get your location. Try again or search for a city.',
        debugDetails: kDebugMode ? error.toString() : null,
        requestId: requestId,
      );
    }
  }

  Future<void> _load(Future<WeatherForecast> Function() request) async {
    _retryRequest = () => _load(request);
    final requestId = ++_requestId;
    _beginLoading();
    try {
      final forecast = await request();
      if (requestId != _requestId) return;
      _forecast = forecast;
      _state = LoadState.loaded;
      _errorMessage = null;
      _debugDetails = null;
      _locationAction = WeatherLocationAction.none;
    } on WeatherApiException catch (error) {
      _setError(
        error.message,
        debugDetails: error.debugDetails,
        requestId: requestId,
      );
    } on Object catch (error) {
      _setError(
        'Couldn’t load weather. Check your connection and try again.',
        debugDetails: kDebugMode ? error.toString() : null,
        requestId: requestId,
      );
    }
    if (requestId == _requestId) notifyListeners();
  }

  void _beginLoading() {
    _state = LoadState.loading;
    _errorMessage = null;
    _debugDetails = null;
    _locationAction = WeatherLocationAction.none;
    notifyListeners();
  }

  void _setError(
    String message, {
    String? debugDetails,
    WeatherLocationAction action = WeatherLocationAction.none,
    int? requestId,
  }) {
    if (requestId != null && requestId != _requestId) return;
    _state = LoadState.error;
    _errorMessage = message;
    _debugDetails = debugDetails;
    _locationAction = action;
    notifyListeners();
  }

  Future<void> retry() async {
    final request = _retryRequest;
    if (request != null) await request();
  }

  Future<void> openLocationSettings() async {
    switch (_locationAction) {
      case WeatherLocationAction.openAppSettings:
        await Geolocator.openAppSettings();
      case WeatherLocationAction.openLocationSettings:
        await Geolocator.openLocationSettings();
      case WeatherLocationAction.none:
        break;
    }
  }

  @override
  void dispose() {
    if (_ownsService) _service.dispose();
    super.dispose();
  }
}
