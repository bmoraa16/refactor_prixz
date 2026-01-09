import '../entities/account.dart';

abstract interface class AccountsRepository {
  Future<List<Account>> getAll();
  Future<Account> upsert(Account account);
  Future<void> delete(int id);
}
