import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/state/load_state.dart';
import '../domain/place.dart';
import '../domain/places_failure.dart';
import '../domain/places_search_result.dart';
import '../domain/usecases/get_favorite_places.dart';
import '../domain/usecases/search_places.dart';
import '../domain/usecases/set_place_favorite.dart';

class PlacesProvider extends ChangeNotifier {
  PlacesProvider({
    required SearchPlaces searchPlaces,
    required GetFavoritePlaces getFavoritePlaces,
    required SetPlaceFavorite setPlaceFavorite,
  }) : _searchPlaces = searchPlaces,
       _getFavoritePlaces = getFavoritePlaces,
       _setPlaceFavorite = setPlaceFavorite {
    _loadFuture = _loadPlaces(query: '');
  }

  final SearchPlaces _searchPlaces;
  final GetFavoritePlaces _getFavoritePlaces;
  final SetPlaceFavorite _setPlaceFavorite;
  Timer? _searchTimer;
  List<Place> _places = [];
  final Set<String> _favoriteNames = {};
  final Map<String, Place> _favoritePlaces = {};
  String _query = '';
  String _region = 'All';
  bool _savedOnly = false;
  bool _usingSampleData = false;
  LoadState _state = LoadState.loading;
  String? _errorMessage;
  String? _debugDetails;
  int _requestId = 0;
  int _accountRevision = 0;
  late Future<List<Place>> _loadFuture;

  LoadState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get debugDetails => _debugDetails;
  String get query => _query;
  String get region => _region;
  bool get savedOnly => _savedOnly;
  bool get usingSampleData => _usingSampleData;
  Set<String> get favoriteNames => Set<String>.unmodifiable(_favoriteNames);
  List<Place> get favorites => List<Place>.unmodifiable(_favoritePlaces.values);
  Future<List<Place>> get loadFuture => _loadFuture;

  List<Place> get visiblePlaces {
    return _places.where((place) {
      final matchesRegion = _region == 'All' || place.region == _region;
      final matchesSaved = !_savedOnly || _favoriteNames.contains(place.name);
      return matchesRegion && matchesSaved;
    }).toList();
  }

  Future<List<Place>> _loadPlaces({required String query}) async {
    final requestId = ++_requestId;
    _state = LoadState.loading;
    _errorMessage = null;
    _debugDetails = null;
    try {
      final result = await Future.wait<Object>([
        _searchPlaces(query: query, region: _region),
        _getFavoritePlaces(),
      ]);
      if (requestId != _requestId) return _places;

      final searchResult = result[0] as PlacesSearchResult;
      final favorites = result[1] as List<Place>;
      _places = searchResult.places;
      _usingSampleData = searchResult.usingSampleData;
      _favoritePlaces
        ..clear()
        ..addEntries(favorites.map((place) => MapEntry(place.name, place)));
      _favoriteNames
        ..clear()
        ..addAll(_favoritePlaces.keys);
      _state = _places.isEmpty ? LoadState.empty : LoadState.loaded;
    } on PlacesFailure catch (error) {
      if (requestId != _requestId) return _places;
      _errorMessage = error.message;
      _debugDetails = error.debugDetails;
      _state = LoadState.error;
    } on Object catch (error) {
      if (requestId != _requestId) return _places;
      _errorMessage =
          'Couldn’t load countries. Check your connection and try again.';
      _debugDetails = kDebugMode ? error.toString() : null;
      _state = LoadState.error;
    } finally {
      if (requestId == _requestId) notifyListeners();
    }
    return _places;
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
    _loadFuture = _loadPlaces(query: _query.trim());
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
    if (place == null) return;

    final isFavorite = _favoriteNames.contains(placeName);
    if (isFavorite) {
      _favoriteNames.remove(placeName);
      _favoritePlaces.remove(placeName);
    } else {
      _favoriteNames.add(placeName);
      _favoritePlaces[placeName] = place;
    }
    notifyListeners();
    unawaited(_persistFavorite(place, !isFavorite));
  }

  Future<void> _persistFavorite(Place place, bool isFavorite) async {
    try {
      await _setPlaceFavorite(place, isFavorite: isFavorite);
    } on Object catch (error) {
      debugPrint('Couldn’t save country favorite: $error');
    }
  }

  Future<void> retry() async {
    _loadFuture = _loadPlaces(query: _query.trim());
    notifyListeners();
    await _loadFuture;
  }

  Future<void> refreshFavorites() async {
    final revision = _accountRevision;
    try {
      final favorites = await _getFavoritePlaces();
      if (revision != _accountRevision) return;
      _favoritePlaces
        ..clear()
        ..addEntries(favorites.map((place) => MapEntry(place.name, place)));
      _favoriteNames
        ..clear()
        ..addAll(_favoritePlaces.keys);
      notifyListeners();
    } on Object catch (error) {
      debugPrint('Couldn’t refresh saved countries: $error');
    }
  }

  /// Removes the previous account's saved countries from the visible state.
  void beginAccountChange() {
    _accountRevision++;
    _requestId++;
    _favoriteNames.clear();
    _favoritePlaces.clear();
    _loadFuture = _loadPlaces(query: _query.trim());
    notifyListeners();
  }

  /// Copies device favorites to the signed-in source without replacing matches.
  Future<void> syncGuestFavorites(List<Place> guestFavorites) async {
    final revision = _accountRevision;
    final savedPlaces = await _getFavoritePlaces();
    if (revision != _accountRevision) return;
    final savedNames = savedPlaces.map((place) => place.name).toSet();
    for (final place in guestFavorites) {
      if (revision != _accountRevision) return;
      if (savedNames.add(place.name)) {
        await _setPlaceFavorite(place, isFavorite: true);
      }
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _requestId++;
    super.dispose();
  }
}
