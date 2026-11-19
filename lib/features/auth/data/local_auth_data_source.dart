import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../../core/storage/local_database.dart';
import '../../../core/utils/password_hash.dart';
import '../domain/app_user.dart';
import '../domain/local_account.dart';

class LocalAuthException implements Exception {
  const LocalAuthException(this.message);

  final String message;
}

/// Блок 10.3: локальные учебные учётные записи хранятся в SQLite.
class LocalAuthDataSource {
  LocalAuthDataSource(this._database);

  final LocalDatabase _database;
  final Random _random = Random.secure();
  final Uuid _uuid = const Uuid();

  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (await _database.findAccount(cleanEmail) != null) {
      throw const LocalAuthException(
        'An account with this email already exists. Sign in instead.',
      );
    }

    final salt = List<int>.generate(
      16,
      (_) => _random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    final account = LocalAccount(
      uid: _uuid.v4(),
      name: name.trim().isEmpty ? cleanEmail.split('@').first : name.trim(),
      email: cleanEmail,
      passwordSalt: salt,
      passwordHash: hashLocalPassword(salt, password),
    );
    try {
      await _database.createAccount(account);
    } on Exception {
      throw const LocalAuthException(
        'Could not create this account. Try again.',
      );
    }
    return _toUser(account);
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final account = await _database.findAccount(email.trim().toLowerCase());
    if (account == null ||
        hashLocalPassword(account.passwordSalt, password) !=
            account.passwordHash) {
      throw const LocalAuthException('Email or password is incorrect.');
    }
    return _toUser(account);
  }

  AppUser _toUser(LocalAccount account) {
    return AppUser(
      uid: account.uid,
      name: account.name,
      email: account.email,
      isGuest: false,
    );
  }
}
