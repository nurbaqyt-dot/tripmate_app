import '../app_user.dart';
import '../session_repository.dart';

class SaveUserSession {
  const SaveUserSession(this._repository);

  final SessionRepository _repository;

  Future<void> call(AppUser? user) => _repository.saveSession(user);
}
