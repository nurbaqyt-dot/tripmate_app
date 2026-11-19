import '../app_user.dart';
import '../session_repository.dart';

class LoadUserSession {
  const LoadUserSession(this._repository);

  final SessionRepository _repository;

  Future<AppUser?> call() => _repository.loadSession();
}
