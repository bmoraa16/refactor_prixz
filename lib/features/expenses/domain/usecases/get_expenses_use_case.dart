import '../entities/expense.dart';
import '../repositories/expenses_repository.dart';

class GetExpensesUseCase {
  final ExpensesRepository repo;
  GetExpensesUseCase(this.repo);
  Future<List<Expense>> call() => repo.getAll();
}
