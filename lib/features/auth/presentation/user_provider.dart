import 'package:flutter/foundation.dart';

import '../domain/app_user.dart';
import '../domain/auth_failure.dart';
import '../domain/usecases/create_local_account.dart';
import '../domain/usecases/load_user_session.dart';
import '../domain/usecases/save_user_session.dart';
import '../domain/usecases/sign_in_local_account.dart';

class UserProvider extends ChangeNotifier {
  UserProvider({
    required CreateLocalAccount createAccount,
    required SignInLocalAccount signIn,
    required LoadUserSession loadSession,
    required SaveUserSession saveSession,
  }) : _createAccount = createAccount,
       _signIn = signIn,
       _loadSession = loadSession,
       _saveSession = saveSession;

  final CreateLocalAccount _createAccount;
  final SignInLocalAccount _signIn;
  final LoadUserSession _loadSession;
  final SaveUserSession _saveSession;
  AppUser _user = AppUser.guest;
  bool _hasSession = false;
  bool _isLoaded = false;

  AppUser get user => _user;
  bool get hasSession => _hasSession;
  bool get isLoaded => _isLoaded;

  Future<void> loadSession() async {
    try {
      final savedUser = await _loadSession();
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
    await _saveSession(_user);
  }

  Future<String?> createLocalAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _activate(
        await _createAccount(name: name, email: email, password: password),
      );
      return null;
    } on AuthFailure catch (error) {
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
      await _activate(await _signIn(email: email, password: password));
      return null;
    } on AuthFailure catch (error) {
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
    await _saveSession(user);
  }

  Future<void> signOut() async {
    _user = AppUser.guest;
    _hasSession = false;
    notifyListeners();
    await _saveSession(null);
  }
}
