import '../../domain/entities/expense.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../datasources/expenses_local_datasource.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  final ExpensesLocalDataSource local;
  ExpensesRepositoryImpl(this.local);

  @override
  Future<void> delete(int id) => local.delete(id);

  @override
  Future<List<Expense>> getAll() => local.getAll();

  @override
  Future<Expense> upsert(Expense expense) => local.upsert(expense);
}
