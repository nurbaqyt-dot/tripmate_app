import 'package:flutter/foundation.dart';

import '../../../core/state/load_state.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../data/seed_data.dart';
import '../data/trips_local_data_source.dart';
import '../domain/trip.dart';

class TripsProvider extends ChangeNotifier {
  TripsProvider({
    required TripsLocalDataSource dataSource,
    required AppPreferences preferences,
  }) : _dataSource = dataSource,
       _preferences = preferences;

  final TripsLocalDataSource _dataSource;
  final AppPreferences _preferences;
  List<Trip> _trips = [];
  LoadState _state = LoadState.loading;
  String? _errorMessage;
  Future<void> _writeQueue = Future<void>.value();

  List<Trip> get trips => List<Trip>.unmodifiable(_trips);
  LoadState get state => _state;
  String? get errorMessage => _errorMessage;

  Future<void> loadTrips() async {
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final wasSeeded = await _preferences.getSeedTripsLoaded();
      var trips = await _dataSource.getTrips();
      if (!wasSeeded) {
        if (trips.isEmpty) {
          await _dataSource.replaceTrips(SeedData.trips);
          trips = await _dataSource.getTrips();
        }
        await _preferences.setSeedTripsLoaded();
      }
      _trips = trips;
      _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    } on Object catch (error) {
      debugPrint('Couldn’t read local trips: $error');
      _errorMessage = 'Your saved trips could not be opened. Try again.';
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<void> addTrip(Trip trip) {
    _trips = [trip, ..._trips];
    _state = LoadState.loaded;
    notifyListeners();
    return _persist(() => _dataSource.saveTrip(trip));
  }

  Future<void> updateTrip(Trip updatedTrip) {
    final index = _trips.indexWhere((trip) => trip.id == updatedTrip.id);
    if (index < 0) return Future<void>.value();
    _trips[index] = updatedTrip;
    notifyListeners();
    return _persist(() => _dataSource.saveTrip(updatedTrip));
  }

  Future<void> deleteTrip(String tripId) {
    final trip = _trips.where((item) => item.id == tripId).firstOrNull;
    if (trip == null) return Future<void>.value();
    _trips.removeWhere((item) => item.id == tripId);
    _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    notifyListeners();
    return _persist(() => _dataSource.deleteTrip(tripId));
  }

  Future<void> replaceTrips(List<Trip> trips) async {
    _trips = List<Trip>.of(trips);
    _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    notifyListeners();
    await _persist(() => _dataSource.replaceTrips(_trips));
  }

  Future<void> _persist(Future<void> Function() write) {
    _writeQueue = _writeQueue.then((_) async {
      try {
        await write();
        _errorMessage = null;
      } on Object catch (error) {
        debugPrint('Couldn’t save local trip changes: $error');
        _errorMessage = 'Couldn’t save local changes: $error';
      }
      notifyListeners();
    });
    return _writeQueue;
  }
}
