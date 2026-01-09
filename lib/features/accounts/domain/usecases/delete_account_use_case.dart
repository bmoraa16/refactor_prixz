import '../../../expenses/domain/repositories/expenses_repository.dart';
import '../repositories/accounts_repository.dart';

class DeleteAccountUseCase {
  final AccountsRepository accountsRepository;
  final ExpensesRepository expensesRepository;

  DeleteAccountUseCase({
    required this.accountsRepository,
    required this.expensesRepository,
  });

  Future<void> call(int accountId) async {
    final expenses = await expensesRepository.getAll();
    final hasExpenses = expenses.any((e) => e.accountId == accountId);
    if (hasExpenses)
      throw Exception('No se puede eliminar una cuenta con gastos');
    await accountsRepository.delete(accountId);
  }
}
