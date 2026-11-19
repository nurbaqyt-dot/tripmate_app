import '../app_user.dart';
import '../auth_repository.dart';

class SignInLocalAccount {
  const SignInLocalAccount(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    return _repository.signIn(email: email, password: password);
  }
}
