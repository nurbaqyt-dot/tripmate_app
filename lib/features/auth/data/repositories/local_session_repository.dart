import '../../../../core/storage/app_preferences.dart';
import '../../domain/app_user.dart';
import '../../domain/session_repository.dart';

class LocalSessionRepository implements SessionRepository {
  const LocalSessionRepository(this._preferences);

  final AppPreferences _preferences;

  @override
  Future<AppUser?> loadSession() => _preferences.getUserSession();

  @override
  Future<void> saveSession(AppUser? user) => _preferences.setUserSession(user);
}
