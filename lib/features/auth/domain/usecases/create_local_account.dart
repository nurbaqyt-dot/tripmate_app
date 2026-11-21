import '../app_user.dart';
import '../auth_repository.dart';

class CreateLocalAccount {
  const CreateLocalAccount(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) {
    return _repository.createAccount(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );
  }
}
