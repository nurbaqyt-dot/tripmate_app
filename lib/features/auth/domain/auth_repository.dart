import 'app_user.dart';

abstract interface class AuthRepository {
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
    required String phone,
  });

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser?> restoreRemoteSession();

  Future<AppUser> signInWithGoogle();

  Future<void> signOutRemote();

  bool get hasRemoteAuth;
}
