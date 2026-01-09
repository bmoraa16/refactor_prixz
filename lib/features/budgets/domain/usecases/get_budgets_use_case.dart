import '../entities/budget.dart';
import '../repositories/budgets_repository.dart';

class GetBudgetsUseCase {
  final BudgetsRepository repo;
  GetBudgetsUseCase(this.repo);

  Future<List<Budget>> call() => repo.getAll();
}
