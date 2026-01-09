import '../../../../core/data/in_memory_database.dart';
import '../../domain/entities/account.dart';

abstract interface class AccountsLocalDataSource {
  Future<List<Account>> getAll();
  Future<Account> upsert(Account account);
  Future<void> delete(int id);
}

class AccountsLocalDataSourceImpl implements AccountsLocalDataSource {
  final InMemoryDatabase db;
  AccountsLocalDataSourceImpl(this.db);

  @override
  Future<List<Account>> getAll() async => List.unmodifiable(db.accounts);

  @override
  Future<Account> upsert(Account account) async {
    if (account.id == 0) {
      final created = account.copyWith(id: db.nextAccountId());
      db.accounts.add(created);
      db.notify();
      return created;
    }
    final idx = db.accounts.indexWhere((a) => a.id == account.id);
    if (idx >= 0) {
      db.accounts[idx] = account;
    } else {
      db.accounts.add(account);
    }
    db.notify();
    return account;
  }

  @override
  Future<void> delete(int id) async {
    db.accounts.removeWhere((a) => a.id == id);
    db.notify();
  }
}
