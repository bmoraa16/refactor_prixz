import '../../../../core/data/in_memory_database.dart';
import '../../domain/entities/budget.dart';

abstract interface class BudgetsLocalDataSource {
  Future<List<Budget>> getAll();
  Future<Budget> upsert(Budget budget);
  Future<void> delete(int id);
}

class BudgetsLocalDataSourceImpl implements BudgetsLocalDataSource {
  final InMemoryDatabase db;
  BudgetsLocalDataSourceImpl(this.db);

  @override
  Future<List<Budget>> getAll() async => List.unmodifiable(db.budgets);

  @override
  Future<Budget> upsert(Budget budget) async {
    if (budget.id == 0) {
      final created = budget.copyWith(id: db.nextBudgetId());
      db.budgets.add(created);
      db.notify();
      return created;
    }
    final idx = db.budgets.indexWhere((b) => b.id == budget.id);
    if (idx >= 0) {
      db.budgets[idx] = budget;
    } else {
      db.budgets.add(budget);
    }
    db.notify();
    return budget;
  }

  @override
  Future<void> delete(int id) async {
    db.budgets.removeWhere((b) => b.id == id);
    db.notify();
  }
}
