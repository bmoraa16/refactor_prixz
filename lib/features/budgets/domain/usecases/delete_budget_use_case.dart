import '../repositories/budgets_repository.dart';

class DeleteBudgetUseCase {
  final BudgetsRepository repo;
  DeleteBudgetUseCase(this.repo);

  Future<void> call(int id) => repo.delete(id);
}
