import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../core/config/api_keys.dart';
import '../../domain/place.dart';
import '../models/place_model.dart';

/// Читаемое описание ошибки API; ответ сервера показывается только в debug.
class PlacesRemoteException implements Exception {
  const PlacesRemoteException(this.message, {this.debugDetails});

  final String message;
  final String? debugDetails;

  @override
  String toString() => message;
}

/// HTTP-клиент стран. При отсутствии личного ключа отдаёт демонстрационные данные.
class PlacesRemoteDataSource {
  PlacesRemoteDataSource({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _host = 'api.restcountries.com';
  static const String _basePath = '/countries/v5';
  static const String _demoKey = 'rc_live_demo';

  final http.Client _client;
  final bool _ownsClient;

  bool get usingSampleData =>
      restCountriesApiKey.trim().isEmpty ||
      restCountriesApiKey.trim() == _demoKey;

  Future<List<Place>> fetchPlaces({String query = '', String region = 'All'}) {
    if (usingSampleData) {
      return Future<List<Place>>.value(
        _samplePlaces(query: query, region: region),
      );
    }
    return _fetchRemote(query: query.trim(), region: region);
  }

  Future<List<Place>> _fetchRemote({
    required String query,
    required String region,
  }) async {
    final path = query.isEmpty ? _basePath : '$_basePath/name';
    final parameters = <String, String>{
      'limit': '30',
      'response_fields': 'names.common,capitals,region,flag.url_png,population',
    };
    if (query.isNotEmpty) parameters['q'] = query;
    if (region != 'All') parameters['region'] = region;

    try {
      final response = await _client
          .get(
            Uri.https(_host, path, parameters),
            headers: {'Authorization': 'Bearer ${restCountriesApiKey.trim()}'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 404) return [];
      if (response.statusCode == 429) {
        throw const PlacesRemoteException(
          'Too many requests. Try again shortly.',
        );
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const PlacesRemoteException(
          'Couldn’t load countries. Check your API key.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw PlacesRemoteException(
          'Couldn’t load countries. The country service returned an error.',
          debugDetails: _debugBody(response.body),
        );
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw PlacesRemoteException(
          'Couldn’t read the country data. Please try again.',
          debugDetails: _debugBody(response.body),
        );
      }
      if (decoded is! Map<String, dynamic>) {
        throw PlacesRemoteException(
          'Couldn’t read the country data. Please try again.',
          debugDetails: _debugBody(response.body),
        );
      }
      final data = decoded['data'];
      if (data is! Map<String, dynamic> || data['objects'] is! List) {
        throw PlacesRemoteException(
          'Couldn’t read the country data. Please try again.',
          debugDetails: _debugBody(response.body),
        );
      }

      try {
        final places = <Place>[];
        for (final object in data['objects'] as List<dynamic>) {
          if (object is! Map<String, dynamic>) {
            throw PlacesRemoteException(
              'Couldn’t read the country data. Please try again.',
              debugDetails: _debugBody(response.body),
            );
          }
          places.add(PlaceModel.fromJson(object).toEntity());
        }
        return places;
      } on FormatException {
        throw PlacesRemoteException(
          'Couldn’t read the country data. Please try again.',
          debugDetails: _debugBody(response.body),
        );
      }
    } on TimeoutException {
      throw const PlacesRemoteException(
        'The country search timed out. Check your connection and try again.',
      );
    } on http.ClientException {
      throw const PlacesRemoteException(
        'Couldn’t load countries. Check your connection and try again.',
      );
    } on FormatException catch (error) {
      throw PlacesRemoteException(
        'Couldn’t read the country data. Please try again.',
        debugDetails: _debugBody(error.message),
      );
    }
  }

  String? _debugBody(String body) {
    if (!kDebugMode || body.isEmpty) return null;
    return body.length > 1400 ? '${body.substring(0, 1400)}…' : body;
  }

  List<Place> _samplePlaces({required String query, required String region}) {
    final normalizedQuery = query.trim().toLowerCase();
    return _samples.where((place) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          place.name.toLowerCase().contains(normalizedQuery) ||
          (place.capital?.toLowerCase().contains(normalizedQuery) ?? false);
      final matchesRegion = region == 'All' || place.region == region;
      return matchesQuery && matchesRegion;
    }).toList();
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }

  static const List<Place> _samples = [
    Place(
      name: 'Australia',
      capital: 'Canberra',
      region: 'Oceania',
      population: 26974000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/au.png',
    ),
    Place(
      name: 'Brazil',
      capital: 'Brasília',
      region: 'Americas',
      population: 212583750,
      flagUrl: 'https://flags.restcountries.com/v5/w320/br.png',
    ),
    Place(
      name: 'Canada',
      capital: 'Ottawa',
      region: 'Americas',
      population: 40097761,
      flagUrl: 'https://flags.restcountries.com/v5/w320/ca.png',
    ),
    Place(
      name: 'Egypt',
      capital: 'Cairo',
      region: 'Africa',
      population: 107271260,
      flagUrl: 'https://flags.restcountries.com/v5/w320/eg.png',
    ),
    Place(
      name: 'France',
      capital: 'Paris',
      region: 'Europe',
      population: 68426000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/fr.png',
    ),
    Place(
      name: 'Germany',
      capital: 'Berlin',
      region: 'Europe',
      population: 83783942,
      flagUrl: 'https://flags.restcountries.com/v5/w320/de.png',
    ),
    Place(
      name: 'Greece',
      capital: 'Athens',
      region: 'Europe',
      population: 10413982,
      flagUrl: 'https://flags.restcountries.com/v5/w320/gr.png',
    ),
    Place(
      name: 'Iceland',
      capital: 'Reykjavík',
      region: 'Europe',
      population: 393349,
      flagUrl: 'https://flags.restcountries.com/v5/w320/is.png',
    ),
    Place(
      name: 'India',
      capital: 'New Delhi',
      region: 'Asia',
      population: 1428627663,
      flagUrl: 'https://flags.restcountries.com/v5/w320/in.png',
    ),
    Place(
      name: 'Indonesia',
      capital: 'Jakarta',
      region: 'Asia',
      population: 278696200,
      flagUrl: 'https://flags.restcountries.com/v5/w320/id.png',
    ),
    Place(
      name: 'Italy',
      capital: 'Rome',
      region: 'Europe',
      population: 58989749,
      flagUrl: 'https://flags.restcountries.com/v5/w320/it.png',
    ),
    Place(
      name: 'Japan',
      capital: 'Tokyo',
      region: 'Asia',
      population: 124500000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/jp.png',
    ),
    Place(
      name: 'Kazakhstan',
      capital: 'Astana',
      region: 'Asia',
      population: 20139600,
      flagUrl: 'https://flags.restcountries.com/v5/w320/kz.png',
    ),
    Place(
      name: 'Kenya',
      capital: 'Nairobi',
      region: 'Africa',
      population: 55100586,
      flagUrl: 'https://flags.restcountries.com/v5/w320/ke.png',
    ),
    Place(
      name: 'Mexico',
      capital: 'Mexico City',
      region: 'Americas',
      population: 130861007,
      flagUrl: 'https://flags.restcountries.com/v5/w320/mx.png',
    ),
    Place(
      name: 'Morocco',
      capital: 'Rabat',
      region: 'Africa',
      population: 37840044,
      flagUrl: 'https://flags.restcountries.com/v5/w320/ma.png',
    ),
    Place(
      name: 'New Zealand',
      capital: 'Wellington',
      region: 'Oceania',
      population: 5307100,
      flagUrl: 'https://flags.restcountries.com/v5/w320/nz.png',
    ),
    Place(
      name: 'Norway',
      capital: 'Oslo',
      region: 'Europe',
      population: 5550203,
      flagUrl: 'https://flags.restcountries.com/v5/w320/no.png',
    ),
    Place(
      name: 'Peru',
      capital: 'Lima',
      region: 'Americas',
      population: 34352200,
      flagUrl: 'https://flags.restcountries.com/v5/w320/pe.png',
    ),
    Place(
      name: 'Portugal',
      capital: 'Lisbon',
      region: 'Europe',
      population: 10639726,
      flagUrl: 'https://flags.restcountries.com/v5/w320/pt.png',
    ),
    Place(
      name: 'Singapore',
      capital: 'Singapore',
      region: 'Asia',
      population: 6040000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/sg.png',
    ),
    Place(
      name: 'South Africa',
      capital: 'Pretoria',
      region: 'Africa',
      population: 63310000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/za.png',
    ),
    Place(
      name: 'South Korea',
      capital: 'Seoul',
      region: 'Asia',
      population: 51750000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/kr.png',
    ),
    Place(
      name: 'Spain',
      capital: 'Madrid',
      region: 'Europe',
      population: 49316000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/es.png',
    ),
    Place(
      name: 'Switzerland',
      capital: 'Bern',
      region: 'Europe',
      population: 9000000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/ch.png',
    ),
    Place(
      name: 'Thailand',
      capital: 'Bangkok',
      region: 'Asia',
      population: 65950000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/th.png',
    ),
    Place(
      name: 'Türkiye',
      capital: 'Ankara',
      region: 'Asia',
      population: 85372377,
      flagUrl: 'https://flags.restcountries.com/v5/w320/tr.png',
    ),
    Place(
      name: 'United Arab Emirates',
      capital: 'Abu Dhabi',
      region: 'Asia',
      population: 11294200,
      flagUrl: 'https://flags.restcountries.com/v5/w320/ae.png',
    ),
    Place(
      name: 'United Kingdom',
      capital: 'London',
      region: 'Europe',
      population: 68595000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/gb.png',
    ),
    Place(
      name: 'United States',
      capital: 'Washington, D.C.',
      region: 'Americas',
      population: 340110988,
      flagUrl: 'https://flags.restcountries.com/v5/w320/us.png',
    ),
    Place(
      name: 'Vietnam',
      capital: 'Hanoi',
      region: 'Asia',
      population: 100300000,
      flagUrl: 'https://flags.restcountries.com/v5/w320/vn.png',
    ),
  ];
}
