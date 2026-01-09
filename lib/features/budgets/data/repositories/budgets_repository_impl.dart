import '../../domain/entities/budget.dart';
import '../../domain/repositories/budgets_repository.dart';
import '../datasources/budgets_local_datasource.dart';

class BudgetsRepositoryImpl implements BudgetsRepository {
  final BudgetsLocalDataSource local;
  BudgetsRepositoryImpl(this.local);

  @override
  Future<void> delete(int id) => local.delete(id);

  @override
  Future<List<Budget>> getAll() => local.getAll();

  @override
  Future<Budget> upsert(Budget budget) => local.upsert(budget);
}
