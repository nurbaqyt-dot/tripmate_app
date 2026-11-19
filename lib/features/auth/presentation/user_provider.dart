import 'package:flutter/foundation.dart';

import '../../../core/storage/app_preferences.dart';
import '../data/local_auth_data_source.dart';
import '../domain/app_user.dart';

class UserProvider extends ChangeNotifier {
  UserProvider({
    required AppPreferences preferences,
    required LocalAuthDataSource authDataSource,
  }) : _preferences = preferences,
       _authDataSource = authDataSource;

  final AppPreferences _preferences;
  final LocalAuthDataSource _authDataSource;
  AppUser _user = AppUser.guest;
  bool _hasSession = false;
  bool _isLoaded = false;

  AppUser get user => _user;
  bool get hasSession => _hasSession;
  bool get isLoaded => _isLoaded;

  Future<void> loadSession() async {
    try {
      final savedUser = await _preferences.getUserSession();
      _user = savedUser ?? AppUser.guest;
      _hasSession = savedUser != null;
    } on Object catch (error) {
      debugPrint('Couldn’t restore the local session: $error');
      _user = AppUser.guest;
      _hasSession = false;
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> continueAsGuest() async {
    _user = AppUser.guest;
    _hasSession = true;
    notifyListeners();
    await _preferences.setUserSession(_user);
  }

  Future<String?> createLocalAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _activate(
        await _authDataSource.createAccount(
          name: name,
          email: email,
          password: password,
        ),
      );
      return null;
    } on LocalAuthException catch (error) {
      return error.message;
    } on Object catch (error) {
      debugPrint('Couldn’t create a local account: $error');
      return 'Could not create this account. Try again.';
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _activate(
        await _authDataSource.signIn(email: email, password: password),
      );
      return null;
    } on LocalAuthException catch (error) {
      return error.message;
    } on Object catch (error) {
      debugPrint('Couldn’t sign in to the local account: $error');
      return 'Could not sign in. Try again.';
    }
  }

  Future<void> _activate(AppUser user) async {
    _user = user;
    _hasSession = true;
    notifyListeners();
    await _preferences.setUserSession(user);
  }

  Future<void> signOut() async {
    _user = AppUser.guest;
    _hasSession = false;
    notifyListeners();
    await _preferences.setUserSession(null);
  }
}
