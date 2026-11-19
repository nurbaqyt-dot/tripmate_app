import 'package:flutter/foundation.dart';

import '../../features/auth/data/models/local_account_model.dart';
import '../../features/places/domain/place.dart';
import '../../features/trips/domain/trip.dart';
import 'local_database_memory.dart' as memory;
import 'local_database_memory.dart'
    if (dart.library.io) 'local_database_sqlite.dart'
    as database_impl;

/// Block 10: приложение получает данные через локальный источник хранения.
abstract interface class LocalDatabase {
  Future<List<Trip>> getTrips();
  Future<void> saveTrip(Trip trip);
  Future<void> deleteTrip(String tripId);
  Future<void> replaceTrips(List<Trip> trips);

  Future<List<Place>> getFavorites();
  Future<void> setFavorite(Place place, bool isFavorite);
  Future<List<Place>?> getCachedPlaces(String query);
  Future<void> cachePlaces(String query, List<Place> places);

  Future<LocalAccountModel?> findAccount(String email);
  Future<void> createAccount(LocalAccountModel account);
  Future<void> close();
}

LocalDatabase createLocalDatabase() {
  if (defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.windows) {
    return memory.createLocalDatabase();
  }
  return database_impl.createLocalDatabase();
}
