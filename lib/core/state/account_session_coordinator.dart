import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/user_provider.dart';
import '../../features/places/domain/place.dart';
import '../../features/places/presentation/places_provider.dart';
import '../../features/trips/domain/trip.dart';
import '../../features/trips/presentation/trips_provider.dart';

/// Refreshes account-owned data independently of whichever screen is mounted.
class AccountSessionCoordinator {
  AccountSessionCoordinator({
    required UserProvider users,
    required TripsProvider trips,
    required PlacesProvider places,
  }) : _users = users,
       _trips = trips,
       _places = places,
       _lastSession = _SessionSnapshot.from(users);

  final UserProvider _users;
  final TripsProvider _trips;
  final PlacesProvider _places;
  _SessionSnapshot _lastSession;
  int _revision = 0;
  bool _isStarted = false;
  bool _isDisposed = false;
  String? _lastSyncError;
  Future<void> _currentTransition = Future<void>.value();

  Future<bool> waitForCurrentSync() async {
    while (!_isDisposed) {
      final revision = _revision;
      final transition = _currentTransition;
      await transition;
      if (revision == _revision) return _lastSyncError == null;
    }
    return _lastSyncError == null;
  }

  void start() {
    if (_isStarted || _isDisposed) return;
    _isStarted = true;
    _users.addListener(_handleUserChange);
    if (_lastSession.isLoaded) {
      _startRefresh(_lastSession, null, const [], const []);
    }
  }

  void _handleUserChange() {
    if (_isDisposed) return;
    final previous = _lastSession;
    final current = _SessionSnapshot.from(_users);
    _lastSession = current;
    if (!current.isLoaded || current == previous) return;

    final isGuestToRemoteAccount =
        previous.isLoaded &&
        previous.hasSession &&
        previous.user.isGuest &&
        current.hasSession &&
        current.user.isRemote;
    final guestTrips = isGuestToRemoteAccount
        ? List<Trip>.of(_trips.trips)
        : const <Trip>[];
    final guestFavorites = isGuestToRemoteAccount
        ? List<Place>.of(_places.favorites)
        : const <Place>[];

    _trips.beginAccountChange();
    _places.beginAccountChange();
    _startRefresh(current, previous, guestTrips, guestFavorites);
  }

  void _startRefresh(
    _SessionSnapshot current,
    _SessionSnapshot? previous,
    List<Trip> guestTrips,
    List<Place> guestFavorites,
  ) {
    final revision = ++_revision;
    _lastSyncError = null;
    _currentTransition = _refreshAccountData(
      revision: revision,
      current: current,
      previous: previous,
      guestTrips: guestTrips,
      guestFavorites: guestFavorites,
    );
    unawaited(_currentTransition);
  }

  Future<void> _refreshAccountData({
    required int revision,
    required _SessionSnapshot current,
    required _SessionSnapshot? previous,
    required List<Trip> guestTrips,
    required List<Place> guestFavorites,
  }) async {
    try {
      final shouldMergeGuestData =
          previous?.hasSession == true &&
          previous?.user.isGuest == true &&
          current.hasSession &&
          current.user.isRemote;
      if (shouldMergeGuestData) {
        try {
          await _trips.syncGuestTrips(guestTrips);
        } on StateError {
          rethrow;
        } on Object catch (error) {
          if (revision == _revision) _lastSyncError = error.toString();
          debugPrint('Could not sync Guest trips: $error');
        }
        if (_isDisposed || revision != _revision) return;
        try {
          await _places.syncGuestFavorites(guestFavorites);
        } on StateError {
          rethrow;
        } on Object catch (error) {
          if (revision == _revision) _lastSyncError = error.toString();
          debugPrint('Could not sync Guest favorites: $error');
        }
      }

      if (_isDisposed || revision != _revision) return;
      await Future.wait([_trips.loadTrips(), _places.refreshFavorites()]);
    } on StateError {
      rethrow;
    } on Object catch (error) {
      if (!_isDisposed && revision == _revision) {
        _lastSyncError = error.toString();
      }
      debugPrint('Could not refresh data for the active account: $error');
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _revision++;
    if (_isStarted) _users.removeListener(_handleUserChange);
  }
}

@immutable
class _SessionSnapshot {
  const _SessionSnapshot({
    required this.isLoaded,
    required this.hasSession,
    required this.user,
  });

  factory _SessionSnapshot.from(UserProvider users) => _SessionSnapshot(
    isLoaded: users.isLoaded,
    hasSession: users.hasSession,
    user: users.user,
  );

  final bool isLoaded;
  final bool hasSession;
  final AppUser user;

  @override
  bool operator ==(Object other) =>
      other is _SessionSnapshot &&
      other.isLoaded == isLoaded &&
      other.hasSession == hasSession &&
      other.user == user;

  @override
  int get hashCode => Object.hash(isLoaded, hasSession, user);
}
