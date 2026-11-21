import '../auth_repository.dart';

class SignOutRemote {
  const SignOutRemote(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOutRemote();
}
