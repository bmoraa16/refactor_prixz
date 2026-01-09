import '../../../../core/data/in_memory_database.dart';
import '../../domain/entities/expense.dart';

abstract interface class ExpensesLocalDataSource {
  Future<List<Expense>> getAll();
  Future<Expense> upsert(Expense expense);
  Future<void> delete(int id);
}

class ExpensesLocalDataSourceImpl implements ExpensesLocalDataSource {
  final InMemoryDatabase db;
  ExpensesLocalDataSourceImpl(this.db);

  @override
  Future<List<Expense>> getAll() async => List.unmodifiable(db.expenses);

  @override
  Future<Expense> upsert(Expense expense) async {
    if (expense.id == 0) {
      final created = expense.copyWith(id: db.nextExpenseId());
      db.expenses.add(created);
      db.notify();
      return created;
    }
    final idx = db.expenses.indexWhere((e) => e.id == expense.id);
    if (idx >= 0) {
      db.expenses[idx] = expense;
    } else {
      db.expenses.add(expense);
    }
    db.notify();
    return expense;
  }

  @override
  Future<void> delete(int id) async {
    db.expenses.removeWhere((e) => e.id == id);
    db.notify();
  }
}
