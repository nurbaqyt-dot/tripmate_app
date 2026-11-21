import 'package:flutter/foundation.dart';

import '../../../core/state/load_state.dart';
import '../domain/trip_backup.dart';
import '../domain/trip.dart';
import '../domain/usecases/delete_trip.dart';
import '../domain/usecases/export_trip_backup.dart';
import '../domain/usecases/import_trip_backup.dart';
import '../domain/usecases/list_trip_backups.dart';
import '../domain/usecases/load_trips.dart';
import '../domain/usecases/merge_guest_trips.dart';
import '../domain/usecases/replace_trips.dart';
import '../domain/usecases/save_trip.dart';

class TripsProvider extends ChangeNotifier {
  TripsProvider({
    required LoadTrips loadTrips,
    required SaveTrip saveTrip,
    required DeleteTrip deleteTrip,
    required ReplaceTrips replaceTrips,
    required ExportTripBackup exportTripBackup,
    required ListTripBackups listTripBackups,
    required ImportTripBackup importTripBackup,
    required MergeGuestTrips mergeGuestTrips,
  }) : _loadTrips = loadTrips,
       _saveTrip = saveTrip,
       _deleteTrip = deleteTrip,
       _replaceTrips = replaceTrips,
       _exportTripBackup = exportTripBackup,
       _listTripBackups = listTripBackups,
       _importTripBackup = importTripBackup,
       _mergeGuestTrips = mergeGuestTrips;

  final LoadTrips _loadTrips;
  final SaveTrip _saveTrip;
  final DeleteTrip _deleteTrip;
  final ReplaceTrips _replaceTrips;
  final ExportTripBackup _exportTripBackup;
  final ListTripBackups _listTripBackups;
  final ImportTripBackup _importTripBackup;
  final MergeGuestTrips _mergeGuestTrips;
  List<Trip> _trips = [];
  LoadState _state = LoadState.loading;
  String? _errorMessage;
  Future<void> _writeQueue = Future<void>.value();
  int _loadRevision = 0;
  int _accountRevision = 0;

  List<Trip> get trips => List<Trip>.unmodifiable(_trips);
  LoadState get state => _state;
  String? get errorMessage => _errorMessage;

  /// Hides the previous account's in-memory trips while the new source loads.
  void beginAccountChange() {
    _accountRevision++;
    _loadRevision++;
    _trips = [];
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadTrips() async {
    final revision = ++_loadRevision;
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final loadedTrips = await _loadTrips();
      if (revision != _loadRevision) return;
      _trips = loadedTrips;
      _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    } on Object catch (error) {
      if (revision != _loadRevision) return;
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
    return _persist(() => _saveTrip(trip));
  }

  Future<void> updateTrip(Trip updatedTrip) {
    final index = _trips.indexWhere((trip) => trip.id == updatedTrip.id);
    if (index < 0) return Future<void>.value();
    _trips[index] = updatedTrip;
    notifyListeners();
    return _persist(() => _saveTrip(updatedTrip));
  }

  Future<void> deleteTrip(String tripId) {
    final trip = _trips.where((item) => item.id == tripId).firstOrNull;
    if (trip == null) return Future<void>.value();
    _trips.removeWhere((item) => item.id == tripId);
    _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    notifyListeners();
    return _persist(() => _deleteTrip(tripId));
  }

  Future<void> replaceTrips(List<Trip> trips) async {
    _trips = List<Trip>.of(trips);
    _state = _trips.isEmpty ? LoadState.empty : LoadState.loaded;
    notifyListeners();
    await _persist(() => _replaceTrips(_trips));
  }

  Future<void> syncGuestTrips(List<Trip> guestTrips) =>
      _mergeGuestTripsForCurrentAccount(guestTrips, _accountRevision);

  Future<void> _mergeGuestTripsForCurrentAccount(
    List<Trip> guestTrips,
    int revision,
  ) async {
    if (revision != _accountRevision) return;
    await _mergeGuestTrips(guestTrips);
  }

  Future<String> exportBackup() => _exportTripBackup(trips);

  Future<List<TripBackup>> listBackups() => _listTripBackups();

  Future<List<Trip>> importBackup(String filePath) =>
      _importTripBackup(filePath);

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
