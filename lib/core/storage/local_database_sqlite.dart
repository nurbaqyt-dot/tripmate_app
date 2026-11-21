import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../../features/auth/data/models/local_account_model.dart';
import '../../features/places/domain/place.dart';
import '../../features/trips/domain/trip.dart';
import 'local_database.dart';

LocalDatabase createLocalDatabase() => SqfliteLocalDatabase();

class SqfliteLocalDatabase implements LocalDatabase {
  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;

    final databasePath = await getDatabasesPath();
    final filePath = path.join(databasePath, 'tripmate_local.db');
    _database = await openDatabase(
      filePath,
      version: 4,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, version) => _createLatestSchema(database),
      onUpgrade: _upgradeSchema,
    );
    return _database!;
  }

  Future<void> _createLatestSchema(DatabaseExecutor database) async {
    await database.execute('''
      CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        country TEXT NOT NULL,
        city TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        budget REAL NOT NULL,
        coverId TEXT NOT NULL,
        note TEXT,
        places_json TEXT NOT NULL DEFAULT '[]'
      )
    ''');
    await database.execute('''
      CREATE TABLE packing_items (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        isDone INTEGER NOT NULL DEFAULT 0,
        position INTEGER NOT NULL,
        FOREIGN KEY (trip_id) REFERENCES trips (id) ON DELETE CASCADE
      )
    ''');
    await database.execute('''
      CREATE TABLE favorites (
        name TEXT PRIMARY KEY,
        place_json TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE places_cache (
        query TEXT PRIMARY KEY,
        places_json TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE local_accounts (
        uid TEXT PRIMARY KEY,
        email TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        phone TEXT NOT NULL DEFAULT '',
        password_salt TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeSchema(
    Database database,
    int oldVersion,
    int newVersion,
  ) async {
    // Block 10.3: первая версия хранит поездки и пункты чек-листа.
    if (oldVersion < 2) {
      await database.execute(
        "ALTER TABLE trips ADD COLUMN places_json TEXT NOT NULL DEFAULT '[]'",
      );
      await database.execute('''
        CREATE TABLE favorites (
          name TEXT PRIMARY KEY,
          place_json TEXT NOT NULL
        )
      ''');
      await database.execute('''
        CREATE TABLE places_cache (
          query TEXT PRIMARY KEY,
          places_json TEXT NOT NULL,
          cached_at TEXT NOT NULL
        )
      ''');
      await database.execute('''
        CREATE TABLE local_accounts (
          uid TEXT PRIMARY KEY,
          email TEXT NOT NULL UNIQUE,
          name TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      await database.execute(
        "ALTER TABLE local_accounts ADD COLUMN password_salt TEXT NOT NULL DEFAULT ''",
      );
      await database.execute(
        "ALTER TABLE local_accounts ADD COLUMN password_hash TEXT NOT NULL DEFAULT ''",
      );
      await database.execute(
        "ALTER TABLE local_accounts ADD COLUMN created_at TEXT NOT NULL DEFAULT ''",
      );
    }
    if (oldVersion < 4) {
      await database.execute(
        "ALTER TABLE local_accounts ADD COLUMN phone TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  @override
  Future<List<Trip>> getTrips() async {
    final database = await _db;
    final rows = await database.query('trips', orderBy: 'startDate ASC');
    final trips = <Trip>[];

    for (final row in rows) {
      final items = await database.query(
        'packing_items',
        where: 'trip_id = ?',
        whereArgs: [row['id']],
        orderBy: 'position ASC',
      );
      final places = jsonDecode(row['places_json'] as String);
      trips.add(
        Trip.fromJson({
          ...row,
          'packingItems': items
              .map(
                (item) => {
                  'id': item['id'],
                  'title': item['title'],
                  'category': item['category'],
                  'isDone': (item['isDone'] as int) == 1,
                  'position': item['position'],
                },
              )
              .toList(),
          'places': places,
        }),
      );
    }
    return trips;
  }

  @override
  Future<void> saveTrip(Trip trip) async {
    final database = await _db;
    await database.transaction((transaction) async {
      await _insertTrip(transaction, trip);
    });
  }

  Future<void> _insertTrip(DatabaseExecutor database, Trip trip) async {
    await database.insert('trips', {
      'id': trip.id,
      'title': trip.title,
      'country': trip.country,
      'city': trip.city,
      'startDate': trip.startDate.toIso8601String(),
      'endDate': trip.endDate.toIso8601String(),
      'budget': trip.budget,
      'coverId': trip.coverId,
      'note': trip.note,
      'places_json': jsonEncode(
        trip.places.map((place) => place.toJson()).toList(),
      ),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await database.delete(
      'packing_items',
      where: 'trip_id = ?',
      whereArgs: [trip.id],
    );
    for (final item in trip.packingItems) {
      await database.insert('packing_items', {
        'id': item.id,
        'trip_id': trip.id,
        'title': item.title,
        'category': item.category.name,
        'isDone': item.isDone ? 1 : 0,
        'position': item.position,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  @override
  Future<void> deleteTrip(String tripId) async {
    final database = await _db;
    await database.delete('trips', where: 'id = ?', whereArgs: [tripId]);
  }

  @override
  Future<void> replaceTrips(List<Trip> trips) async {
    final database = await _db;
    await database.transaction((transaction) async {
      await transaction.delete('packing_items');
      await transaction.delete('trips');
      for (final trip in trips) {
        await _insertTrip(transaction, trip);
      }
    });
  }

  @override
  Future<List<Place>> getFavorites() async {
    final database = await _db;
    final rows = await database.query(
      'favorites',
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map((row) {
      final decoded = jsonDecode(row['place_json'] as String);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Saved country data is invalid.');
      }
      return Place.fromJson(decoded);
    }).toList();
  }

  @override
  Future<void> setFavorite(Place place, bool isFavorite) async {
    final database = await _db;
    if (isFavorite) {
      await database.insert('favorites', {
        'name': place.name,
        'place_json': jsonEncode(place.toJson()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await database.delete(
        'favorites',
        where: 'name = ?',
        whereArgs: [place.name],
      );
    }
  }

  @override
  Future<List<Place>?> getCachedPlaces(String query) async {
    final database = await _db;
    final rows = await database.query(
      'places_cache',
      where: 'query = ?',
      whereArgs: [query],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['places_json'] as String);
    if (decoded is! List) return null;
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Cached country data is invalid.');
      }
      return Place.fromJson(item);
    }).toList();
  }

  @override
  Future<void> cachePlaces(String query, List<Place> places) async {
    final database = await _db;
    await database.insert('places_cache', {
      'query': query,
      'places_json': jsonEncode(places.map((place) => place.toJson()).toList()),
      'cached_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<LocalAccountModel?> findAccount(String email) async {
    final database = await _db;
    final rows = await database.query(
      'local_accounts',
      where: 'email = ?',
      whereArgs: [email.toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return LocalAccountModel(
      uid: row['uid'] as String,
      name: row['name'] as String,
      email: row['email'] as String,
      phone: row['phone'] as String? ?? '',
      passwordSalt: row['password_salt'] as String,
      passwordHash: row['password_hash'] as String,
    );
  }

  @override
  Future<void> createAccount(LocalAccountModel account) async {
    final database = await _db;
    await database.insert('local_accounts', {
      'uid': account.uid,
      'email': account.email.toLowerCase(),
      'name': account.name,
      'phone': account.phone,
      'password_salt': account.passwordSalt,
      'password_hash': account.passwordHash,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
