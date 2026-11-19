import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/state/load_state.dart';
import '../data/places_api_service.dart';
import '../domain/place.dart';

class PlacesProvider extends ChangeNotifier {
  PlacesProvider({PlacesApiService? service})
    : _service = service ?? PlacesApiService(),
      _ownsService = service == null {
    _loadFuture = _loadPlaces(query: '');
  }

  final PlacesApiService _service;
  final bool _ownsService;
  Timer? _searchTimer;
  List<Place> _places = [];
  final Set<String> _favoriteNames = {};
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
      _places = await _service.fetchPlaces(query: query);
      _state = _places.isEmpty ? LoadState.empty : LoadState.loaded;
      return _places;
    } on PlacesApiException catch (error) {
      _errorMessage = error.message;
      _debugDetails = error.debugDetails;
      _state = LoadState.error;
      return [];
    } catch (error) {
      _errorMessage =
          'Couldn’t load countries. Check your connection and try again.';
      _debugDetails = kDebugMode ? error.toString() : null;
      _state = LoadState.error;
      return [];
    } finally {
      notifyListeners();
    }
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
    if (!_favoriteNames.add(placeName)) _favoriteNames.remove(placeName);
    notifyListeners();
    _persist();
  }

  Future<void> retry() async {
    _loadFuture = _loadPlaces(query: _query.trim());
    notifyListeners();
    await _loadFuture;
  }

  void _persist() {
    // TODO block 10: сохранить избранные страны в локальной базе.
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    if (_ownsService) _service.dispose();
    super.dispose();
  }
}
