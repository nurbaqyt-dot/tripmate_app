import 'app_user.dart';

abstract interface class SessionRepository {
  Future<AppUser?> loadSession();

  Future<void> saveSession(AppUser? user);
}
