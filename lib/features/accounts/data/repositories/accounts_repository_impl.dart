import '../../domain/entities/account.dart';
import '../../domain/repositories/accounts_repository.dart';
import '../datasources/accounts_local_datasource.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  final AccountsLocalDataSource local;
  AccountsRepositoryImpl(this.local);

  @override
  Future<void> delete(int id) => local.delete(id);

  @override
  Future<List<Account>> getAll() => local.getAll();

  @override
  Future<Account> upsert(Account account) => local.upsert(account);
}
