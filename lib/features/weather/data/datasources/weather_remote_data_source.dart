import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../domain/weather_forecast.dart';
import '../models/weather_forecast_model.dart';

class WeatherRemoteException implements Exception {
  const WeatherRemoteException(this.message, {this.debugDetails});

  final String message;
  final String? debugDetails;

  @override
  String toString() => message;
}

/// Open-Meteo geocoding and forecast requests. No API key is required.
class WeatherRemoteDataSource {
  WeatherRemoteDataSource({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const Duration _requestTimeout = Duration(seconds: 10);
  static const List<String> _currentVariables = [
    'temperature_2m',
    'precipitation',
    'weather_code',
    'pressure_msl',
    'wind_speed_10m',
  ];
  static const List<String> _dailyVariables = [
    'weather_code',
    'temperature_2m_max',
    'temperature_2m_min',
    'precipitation_sum',
  ];

  final http.Client _client;
  final bool _ownsClient;

  Future<WeatherForecast> fetchByCity(
    String query, {
    String country = '',
  }) async {
    final parts = query
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    final cityQuery = parts.isEmpty ? '' : parts.first;
    final countryQuery = country.trim().isNotEmpty
        ? country.trim()
        : parts.length > 1
        ? parts.skip(1).join(', ')
        : '';
    if (cityQuery.isEmpty) {
      throw const WeatherRemoteException(
        'Enter a city to search for its weather.',
      );
    }

    final geocoding = await _getJson(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': cityQuery,
        'count': '10',
        'language': 'en',
        'format': 'json',
      }),
      serviceName: 'city search',
    );
    final results = geocoding['results'];
    if (results is! List || results.isEmpty) {
      throw const WeatherRemoteException(
        'We couldn’t find that city. Check the spelling and try again.',
      );
    }
    final matchingCountry = countryQuery.isEmpty
        ? null
        : results.whereType<Map<String, dynamic>>().where((result) {
            final resultCountry = result['country'];
            return resultCountry is String &&
                resultCountry.trim().toLowerCase() ==
                    countryQuery.toLowerCase();
          }).firstOrNull;
    final first = matchingCountry ?? results.first;
    if (first is! Map<String, dynamic>) {
      throw const WeatherRemoteException(
        'We couldn’t read the city information. Please try again.',
      );
    }
    final city = first['name'];
    final resolvedCountry = first['country'];
    final latitude = first['latitude'];
    final longitude = first['longitude'];
    if (city is! String || latitude is! num || longitude is! num) {
      throw const WeatherRemoteException(
        'We couldn’t read the city information. Please try again.',
      );
    }
    return _fetchForecast(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      city: city,
      country: resolvedCountry is String ? resolvedCountry : '',
    );
  }

  Future<WeatherForecast> fetchByCoordinates({
    required double latitude,
    required double longitude,
  }) {
    return _fetchForecast(
      latitude: latitude,
      longitude: longitude,
      city: 'Your location',
      country: '',
    );
  }

  Future<WeatherForecast> _fetchForecast({
    required double latitude,
    required double longitude,
    required String city,
    required String country,
  }) async {
    final response = await _getJson(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': latitude.toStringAsFixed(5),
        'longitude': longitude.toStringAsFixed(5),
        'current': _currentVariables.join(','),
        'daily': _dailyVariables.join(','),
        'timezone': 'auto',
        'forecast_days': '7',
      }),
      serviceName: 'weather forecast',
    );
    try {
      return WeatherForecastModel.fromJson(
        response,
        city: city,
        country: country,
        latitude: latitude,
        longitude: longitude,
      );
    } on FormatException catch (error) {
      throw WeatherRemoteException(
        'We couldn’t read the weather data. Please try again.',
        debugDetails: _debugBody(error.message),
      );
    }
  }

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    required String serviceName,
  }) async {
    try {
      final response = await _client.get(uri).timeout(_requestTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WeatherRemoteException(
          'The $serviceName service returned an error. Try again shortly.',
          debugDetails: _debugBody(response.body),
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw WeatherRemoteException(
          'We couldn’t read the $serviceName response. Please try again.',
          debugDetails: _debugBody(response.body),
        );
      }
      return decoded;
    } on TimeoutException {
      throw const WeatherRemoteException(
        'The weather request timed out. Check your connection and try again.',
      );
    } on http.ClientException {
      throw const WeatherRemoteException(
        'Couldn’t load weather. Check your connection and try again.',
      );
    } on FormatException catch (error) {
      throw WeatherRemoteException(
        'We couldn’t read the $serviceName response. Please try again.',
        debugDetails: _debugBody(error.message),
      );
    }
  }

  String? _debugBody(String body) {
    if (!kDebugMode || body.isEmpty) return null;
    return body.length > 1200 ? '${body.substring(0, 1200)}…' : body;
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
