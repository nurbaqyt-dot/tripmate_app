import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/state/load_state.dart';
import '../data/places_local_data_source.dart';
import '../data/places_api_service.dart';
import '../domain/place.dart';

class PlacesProvider extends ChangeNotifier {
  PlacesProvider({
    PlacesApiService? service,
    PlacesLocalDataSource? localDataSource,
  }) : _service = service ?? PlacesApiService(),
       _ownsService = service == null,
       _localDataSource = localDataSource {
    _loadFuture = _loadPlaces(query: '');
  }

  final PlacesApiService _service;
  final bool _ownsService;
  final PlacesLocalDataSource? _localDataSource;
  Timer? _searchTimer;
  List<Place> _places = [];
  final Set<String> _favoriteNames = {};
  final Map<String, Place> _favoritePlaces = {};
  String _query = '';
  String _region = 'All';
  bool _savedOnly = false;
  LoadState _state = LoadState.loading;
  String? _errorMessage;
  String? _debugDetails;
  late Future<List<Place>> _loadFuture;

  LoadState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get debugDetails => _debugDetails;
  String get query => _query;
  String get region => _region;
  bool get savedOnly => _savedOnly;
  bool get usingSampleData => _service.usingSampleData;
  Set<String> get favoriteNames => Set<String>.unmodifiable(_favoriteNames);
  Future<List<Place>> get loadFuture => _loadFuture;

  List<Place> get visiblePlaces {
    return _places.where((place) {
      final matchesRegion = _region == 'All' || place.region == _region;
      final matchesSaved = !_savedOnly || _favoriteNames.contains(place.name);
      return matchesRegion && matchesSaved;
    }).toList();
  }

  Future<List<Place>> _loadPlaces({required String query}) async {
    _state = LoadState.loading;
    _errorMessage = null;
    _debugDetails = null;
    try {
      if (_favoritePlaces.isEmpty && _localDataSource != null) {
        final favorites = await _localDataSource.getFavorites();
        _favoritePlaces
          ..clear()
          ..addEntries(favorites.map((place) => MapEntry(place.name, place)));
        _favoriteNames
          ..clear()
          ..addAll(_favoritePlaces.keys);
      }
      _places = await _service.fetchPlaces(query: query);
      _state = _places.isEmpty ? LoadState.empty : LoadState.loaded;
      final key = query.trim().toLowerCase();
      if (_localDataSource != null) {
        try {
          await _localDataSource.cachePlaces(key, _places);
        } on Object catch (_) {
          // A cache failure should not hide a successful API response.
        }
      }
      return _places;
    } on PlacesApiException catch (error) {
      return _useCachedPlaces(query, error.message, error.debugDetails);
    } catch (error) {
      const message =
          'Couldn’t load countries. Check your connection and try again.';
      return _useCachedPlaces(
        query,
        message,
        kDebugMode ? error.toString() : null,
      );
    } finally {
      notifyListeners();
    }
  }

  Future<List<Place>> _useCachedPlaces(
    String query,
    String message,
    String? debugDetails,
  ) async {
    if (_localDataSource != null) {
      try {
        final cached = await _localDataSource.getCachedPlaces(
          query.trim().toLowerCase(),
        );
        if (cached != null) {
          _places = cached;
          _state = cached.isEmpty ? LoadState.empty : LoadState.loaded;
          _errorMessage = null;
          _debugDetails = null;
          return _places;
        }
      } on Object catch (_) {
        // Show the network error below if cached data is invalid.
      }
    }
    _errorMessage = message;
    _debugDetails = debugDetails;
    _state = LoadState.error;
    return [];
  }

  void updateQuery(String query) {
    _query = query;
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      _loadFuture = _loadPlaces(query: _query.trim());
      notifyListeners();
    });
  }

  void selectRegion(String region) {
    if (_region == region) return;
    _region = region;
    notifyListeners();
  }

  void showSaved(bool savedOnly) {
    if (_savedOnly == savedOnly) return;
    _savedOnly = savedOnly;
    notifyListeners();
  }

  void toggleFavorite(String placeName) {
    final place =
        _favoritePlaces[placeName] ??
        _places.where((item) => item.name == placeName).firstOrNull;
    final isFavorite = _favoriteNames.contains(placeName);
    if (isFavorite) {
      _favoriteNames.remove(placeName);
      _favoritePlaces.remove(placeName);
    } else {
      _favoriteNames.add(placeName);
      if (place != null) {
        _favoritePlaces[placeName] = place;
      }
    }
    notifyListeners();
    if (place != null) {
      unawaited(_persistFavorite(place, !isFavorite));
    }
  }

  Future<void> _persistFavorite(Place place, bool isFavorite) async {
    try {
      await _localDataSource?.setFavorite(place, isFavorite);
    } on Object catch (error) {
      debugPrint('Couldn’t save country favorite: $error');
    }
  }

  Future<void> retry() async {
    _loadFuture = _loadPlaces(query: _query.trim());
    notifyListeners();
    await _loadFuture;
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    if (_ownsService) _service.dispose();
    super.dispose();
  }
}
