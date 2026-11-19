import 'package:flutter/foundation.dart';

import '../../../core/state/load_state.dart';
import '../../../data/seed_data.dart';
import '../domain/trip.dart';

class TripsProvider extends ChangeNotifier {
  List<Trip> _trips = [];
  LoadState _state = LoadState.loading;

  List<Trip> get trips => List<Trip>.unmodifiable(_trips);
  LoadState get state => _state;

  Future<void> loadTrips() async {
    _state = LoadState.loading;
    notifyListeners();
    await Future<void>.delayed(Duration.zero);
    _trips = List<Trip>.of(SeedData.trips);
    _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    notifyListeners();
  }

  void addTrip(Trip trip) {
    _trips = [trip, ..._trips];
    _state = LoadState.loaded;
    notifyListeners();
    _persist();
  }

  void updateTrip(Trip updatedTrip) {
    final index = _trips.indexWhere((trip) => trip.id == updatedTrip.id);
    if (index < 0) return;
    _trips[index] = updatedTrip;
    notifyListeners();
    _persist();
  }

  void deleteTrip(String tripId) {
    _trips.removeWhere((trip) => trip.id == tripId);
    _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    notifyListeners();
    _persist();
  }

  void _persist() {
    // TODO block 10: сохранить поездки через TripsLocalDataSource.
  }
}
