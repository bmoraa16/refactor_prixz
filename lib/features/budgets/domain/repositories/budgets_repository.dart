import '../entities/budget.dart';

abstract interface class BudgetsRepository {
  Future<List<Budget>> getAll();
  Future<Budget> upsert(Budget budget);
  Future<void> delete(int id);
}
