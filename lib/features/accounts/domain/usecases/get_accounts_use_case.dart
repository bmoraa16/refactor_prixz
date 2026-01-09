import '../entities/account.dart';
import '../repositories/accounts_repository.dart';

class GetAccountsUseCase {
  final AccountsRepository repo;
  GetAccountsUseCase(this.repo);

  Future<List<Account>> call() => repo.getAll();
}
