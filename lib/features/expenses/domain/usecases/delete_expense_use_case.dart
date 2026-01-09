import '../repositories/expenses_repository.dart';

class DeleteExpenseUseCase {
  final ExpensesRepository repo;
  DeleteExpenseUseCase(this.repo);
  Future<void> call(int id) => repo.delete(id);
}
