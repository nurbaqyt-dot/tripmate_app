import '../app_user.dart';
import '../auth_repository.dart';

class RestoreRemoteSession {
  const RestoreRemoteSession(this._repository);

  final AuthRepository _repository;

  Future<AppUser?> call() => _repository.restoreRemoteSession();
}
