import '../entities/expense.dart';

abstract interface class ExpensesRepository {
  Future<List<Expense>> getAll();
  Future<Expense> upsert(Expense expense);
  Future<void> delete(int id);
}
