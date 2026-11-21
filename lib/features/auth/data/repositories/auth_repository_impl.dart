import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../../../core/utils/password_hash.dart';
import '../../domain/app_user.dart';
import '../../domain/auth_failure.dart';
import '../../domain/auth_repository.dart';
import '../datasources/firebase_auth_data_source.dart';
import '../datasources/local_auth_data_source.dart';
import '../models/local_account_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._localDataSource, {
    FirebaseAuthDataSource? remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final LocalAuthDataSource _localDataSource;
  final FirebaseAuthDataSource? _remoteDataSource;
  final Random _random = Random.secure();
  final Uuid _uuid = const Uuid();

  @override
  bool get hasRemoteAuth => _remoteDataSource != null;

  @override
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      return remote.createAccount(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
    }

    final cleanEmail = email.trim().toLowerCase();
    if (await _localDataSource.findAccount(cleanEmail) != null) {
      throw const AuthFailure(
        'An account with this email already exists. Sign in instead.',
      );
    }

    final salt = List<int>.generate(
      16,
      (_) => _random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    final account = LocalAccountModel(
      uid: _uuid.v4(),
      name: name.trim().isEmpty ? cleanEmail.split('@').first : name.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      passwordSalt: salt,
      passwordHash: hashLocalPassword(salt, password),
    );
    try {
      await _localDataSource.createAccount(account);
    } on Object catch (_) {
      throw const AuthFailure('Could not create this account. Try again.');
    }
    return _toUser(account);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) return remote.signIn(email: email, password: password);

    final account = await _localDataSource.findAccount(
      email.trim().toLowerCase(),
    );
    if (account == null ||
        hashLocalPassword(account.passwordSalt, password) !=
            account.passwordHash) {
      throw const AuthFailure('Email or password is incorrect.');
    }
    return _toUser(account);
  }

  @override
  Future<AppUser?> restoreRemoteSession() =>
      _remoteDataSource?.restoreSession() ?? Future<AppUser?>.value();

  @override
  Future<AppUser> signInWithGoogle() {
    final remote = _remoteDataSource;
    if (remote == null) {
      throw const AuthFailure(
        'Google sign-in is not configured. Follow the Firebase setup in README.',
      );
    }
    return remote.signInWithGoogle();
  }

  @override
  Future<void> signOutRemote() =>
      _remoteDataSource?.signOut() ?? Future<void>.value();

  AppUser _toUser(LocalAccountModel account) => AppUser(
    uid: account.uid,
    name: account.name,
    email: account.email,
    phone: account.phone,
    isGuest: false,
  );
}
