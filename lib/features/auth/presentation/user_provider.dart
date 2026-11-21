import 'package:flutter/foundation.dart';

import '../domain/app_user.dart';
import '../domain/auth_failure.dart';
import 'auth_state.dart';
import '../domain/usecases/create_local_account.dart';
import '../domain/usecases/load_user_session.dart';
import '../domain/usecases/restore_remote_session.dart';
import '../domain/usecases/save_user_session.dart';
import '../domain/usecases/sign_in_with_google.dart';
import '../domain/usecases/sign_in_local_account.dart';
import '../domain/usecases/sign_out_remote.dart';

class UserProvider extends ChangeNotifier {
  UserProvider({
    required CreateLocalAccount createAccount,
    required SignInLocalAccount signIn,
    required LoadUserSession loadSession,
    required RestoreRemoteSession restoreRemoteSession,
    required SaveUserSession saveSession,
    required SignInWithGoogle signInWithGoogle,
    required SignOutRemote signOutRemote,
  }) : _createAccount = createAccount,
       _signIn = signIn,
       _loadSession = loadSession,
       _saveSession = saveSession,
       _restoreRemoteSession = restoreRemoteSession,
       _signInWithGoogle = signInWithGoogle,
       _signOutRemote = signOutRemote;

  final CreateLocalAccount _createAccount;
  final SignInLocalAccount _signIn;
  final LoadUserSession _loadSession;
  final RestoreRemoteSession _restoreRemoteSession;
  final SaveUserSession _saveSession;
  final SignInWithGoogle _signInWithGoogle;
  final SignOutRemote _signOutRemote;
  AppUser _user = AppUser.guest;
  AuthState _state = const AuthState.initial();
  bool _hasSession = false;
  bool _isLoaded = false;

  AppUser get user => _user;
  AuthState get state => _state;
  bool get hasSession => _hasSession;
  bool get isLoaded => _isLoaded;

  Future<void> loadSession() async {
    try {
      final remoteUser = await _restoreRemoteSession();
      final savedUser = remoteUser ?? await _loadSession();
      _user = savedUser ?? AppUser.guest;
      _hasSession = savedUser != null;
      _state = savedUser == null
          ? const AuthState.initial()
          : savedUser.isGuest
          ? const AuthState.guest()
          : AuthState.authenticated(savedUser);
    } on Object catch (error) {
      debugPrint('Couldn’t restore the local session: $error');
      _user = AppUser.guest;
      _hasSession = false;
      _state = const AuthState.initial();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> continueAsGuest() async {
    await _signOutRemote();
    _user = AppUser.guest;
    _hasSession = true;
    _state = const AuthState.guest();
    notifyListeners();
    await _saveSession(_user);
  }

  Future<String?> createLocalAccount({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _state = const AuthState.loading();
    notifyListeners();
    try {
      await _activate(
        await _createAccount(
          name: name,
          email: email,
          password: password,
          phone: phone,
        ),
      );
      return null;
    } on AuthFailure catch (error) {
      _state = AuthState.error(error.message);
      notifyListeners();
      return error.message;
    } on Object catch (error) {
      debugPrint('Couldn’t create a local account: $error');
      _state = const AuthState.error(
        'Could not create this account. Try again.',
      );
      notifyListeners();
      return 'Could not create this account. Try again.';
    }
  }

  Future<String?> signInWithGoogle() async {
    _state = const AuthState.loading();
    notifyListeners();
    try {
      await _activate(await _signInWithGoogle());
      return null;
    } on AuthFailure catch (error) {
      _state = AuthState.error(error.message);
      notifyListeners();
      return error.message;
    } on Object catch (error) {
      debugPrint('Google sign-in failed: $error');
      const message = 'Could not sign in with Google. Try again.';
      _state = const AuthState.error(message);
      notifyListeners();
      return message;
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    _state = const AuthState.loading();
    notifyListeners();
    try {
      await _activate(await _signIn(email: email, password: password));
      return null;
    } on AuthFailure catch (error) {
      _state = AuthState.error(error.message);
      notifyListeners();
      return error.message;
    } on Object catch (error) {
      debugPrint('Couldn’t sign in to the local account: $error');
      _state = const AuthState.error('Could not sign in. Try again.');
      notifyListeners();
      return 'Could not sign in. Try again.';
    }
  }

  Future<void> _activate(AppUser user) async {
    _user = user;
    _hasSession = true;
    _state = user.isGuest
        ? const AuthState.guest()
        : AuthState.authenticated(user);
    notifyListeners();
    await _saveSession(user);
  }

  Future<void> signOut() async {
    await _signOutRemote();
    _user = AppUser.guest;
    _hasSession = false;
    _state = const AuthState.initial();
    notifyListeners();
    await _saveSession(null);
  }
}
