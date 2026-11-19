import 'app_user.dart';

abstract interface class AuthRepository {
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  });

  Future<AppUser> signIn({required String email, required String password});
}
