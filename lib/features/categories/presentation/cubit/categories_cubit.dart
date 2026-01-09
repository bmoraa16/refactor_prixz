import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/in_memory_database.dart';
import '../../../budgets/domain/entities/budget.dart';
import '../../../budgets/domain/usecases/add_or_update_budget_use_case.dart';
import '../../../budgets/domain/usecases/delete_budget_use_case.dart';
import '../../../budgets/domain/usecases/get_budgets_use_case.dart';
import '../../../expenses/domain/usecases/get_expenses_use_case.dart';
import '../../domain/entities/category.dart';
import '../../domain/usecases/add_or_update_category_use_case.dart';
import '../../domain/usecases/delete_category_use_case.dart';
import '../../domain/usecases/get_categories_use_case.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final InMemoryDatabase db;
  final GetCategoriesUseCase getCategories;
  final AddOrUpdateCategoryUseCase addOrUpdateCategory;
  final DeleteCategoryUseCase deleteCategory;

  final GetExpensesUseCase getExpenses;

  final GetBudgetsUseCase getBudgets;
  final AddOrUpdateBudgetUseCase addOrUpdateBudget;
  final DeleteBudgetUseCase deleteBudget;

  StreamSubscription? _sub;

  CategoriesCubit({
    required this.db,
    required this.getCategories,
    required this.addOrUpdateCategory,
    required this.deleteCategory,
    required this.getExpenses,
    required this.getBudgets,
    required this.addOrUpdateBudget,
    required this.deleteBudget,
  }) : super(CategoriesState.initial()) {
    _sub = db.changes.listen((_) => load());
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final cats = await getCategories();
      final expenses = await getExpenses();
      final budgets = await getBudgets();

      final spentByCat = <int, double>{};
      for (final e in expenses) {
        spentByCat[e.categoryId] = (spentByCat[e.categoryId] ?? 0) + e.amount;
      }

      double monthlyBudgetFor(int catId) {
        final b = budgets
            .where(
              (x) => x.categoryId == catId && x.period == BudgetPeriod.monthly,
            )
            .toList();
        if (b.isEmpty) return 0;
        return b.first.amount;
      }

      final items =
          cats
              .map(
                (c) => CategoryItem(
                  category: c,
                  totalSpent: spentByCat[c.id] ?? 0,
                  monthlyBudget: monthlyBudgetFor(c.id),
                ),
              )
              .toList()
            ..sort((a, b) => a.category.name.compareTo(b.category.name));

      emit(state.copyWith(loading: false, items: items, error: null));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> saveCategory({
    required Category category,
    required double monthlyBudget,
  }) async {
    final saved = await addOrUpdateCategory(category);

    // upsert budget mensual asociado (como en el main original)
    final budgets = await getBudgets();
    final existing = budgets
        .where(
          (b) => b.categoryId == saved.id && b.period == BudgetPeriod.monthly,
        )
        .toList();

    final budget = existing.isEmpty
        ? Budget(
            id: 0,
            categoryId: saved.id,
            amount: monthlyBudget,
            period: BudgetPeriod.monthly,
          )
        : existing.first.copyWith(amount: monthlyBudget);

    await addOrUpdateBudget(budget);
  }

  Future<void> removeCategory(int categoryId) async {
    await deleteCategory(categoryId);

    // Limpia presupuestos de esa categoría (opcional pero recomendado)
    final budgets = await getBudgets();
    final toDelete = budgets.where((b) => b.categoryId == categoryId).toList();
    for (final b in toDelete) {
      await deleteBudget(b.id);
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
