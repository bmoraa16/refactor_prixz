import '../entities/account.dart';
import '../repositories/accounts_repository.dart';

class AddOrUpdateAccountUseCase {
  final AccountsRepository repo;
  AddOrUpdateAccountUseCase(this.repo);

  Future<Account> call(Account account) async {
    if (account.name.trim().isEmpty) throw Exception('El nombre es requerido');
    if (account.initialBalance < 0)
      throw Exception('El saldo no puede ser negativo');
    return repo.upsert(account);
  }
}
