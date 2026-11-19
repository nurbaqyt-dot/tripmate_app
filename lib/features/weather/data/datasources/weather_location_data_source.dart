import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/weather_coordinates.dart';
import '../../domain/weather_failure.dart';

abstract interface class WeatherLocationDataSource {
  Future<WeatherCoordinates> getCurrentCoordinates();

  Future<void> openAppSettings();

  Future<void> openLocationSettings();
}

class GeolocatorWeatherLocationDataSource implements WeatherLocationDataSource {
  const GeolocatorWeatherLocationDataSource();

  @override
  Future<WeatherCoordinates> getCurrentCoordinates() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const WeatherFailure(
          'Turn on location services to get weather near you.',
          locationAction: WeatherLocationAction.openLocationSettings,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const WeatherFailure(
          'Location access is blocked. Allow it in your device settings.',
          locationAction: WeatherLocationAction.openAppSettings,
        );
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        throw const WeatherFailure(
          'Location permission was not granted. You can search for a city instead.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return WeatherCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on WeatherFailure {
      rethrow;
    } on TimeoutException {
      throw const WeatherFailure(
        'We couldn’t get your location in time. Try again or search for a city.',
      );
    } on LocationServiceDisabledException {
      throw const WeatherFailure(
        'Turn on location services to get weather near you.',
        locationAction: WeatherLocationAction.openLocationSettings,
      );
    } on PermissionDeniedException {
      throw const WeatherFailure(
        'Location permission was not granted. You can search for a city instead.',
      );
    } on Object catch (error) {
      throw WeatherFailure(
        kIsWeb
            ? 'Location is unavailable in this browser. Search for a city instead.'
            : 'We couldn’t get your location. Try again or search for a city.',
        debugDetails: kDebugMode ? error.toString() : null,
      );
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
