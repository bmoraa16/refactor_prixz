import '../entities/budget.dart';
import '../repositories/budgets_repository.dart';

class AddOrUpdateBudgetUseCase {
  final BudgetsRepository repo;
  AddOrUpdateBudgetUseCase(this.repo);

  Future<Budget> call(Budget budget) async {
    if (budget.amount < 0)
      throw Exception('El presupuesto no puede ser negativo');
    return repo.upsert(budget);
  }
}
