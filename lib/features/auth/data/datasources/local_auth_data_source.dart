import '../../../../core/storage/local_database.dart';
import '../models/local_account_model.dart';

/// Блок 10.3: локальные учебные учётные записи хранятся в SQLite.
class LocalAuthDataSource {
  LocalAuthDataSource(this._database);

  final LocalDatabase _database;

  Future<LocalAccountModel?> findAccount(String email) =>
      _database.findAccount(email);

  Future<void> createAccount(LocalAccountModel account) =>
      _database.createAccount(account);
}
