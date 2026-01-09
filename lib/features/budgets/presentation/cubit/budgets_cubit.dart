import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internal_test/features/categories/domain/entities/category.dart';

import '../../../../core/data/in_memory_database.dart';
import '../../../categories/domain/usecases/get_categories_use_case.dart';
import '../../../expenses/domain/usecases/get_expenses_use_case.dart';
import '../../domain/entities/budget.dart';
import '../../domain/usecases/add_or_update_budget_use_case.dart';
import '../../domain/usecases/delete_budget_use_case.dart';
import '../../domain/usecases/get_budgets_use_case.dart';
import 'budgets_state.dart';

class BudgetsCubit extends Cubit<BudgetsState> {
  final InMemoryDatabase db;
  final GetBudgetsUseCase getBudgets;
  final AddOrUpdateBudgetUseCase addOrUpdateBudget;
  final DeleteBudgetUseCase deleteBudget;
  final GetCategoriesUseCase getCategories;
  final GetExpensesUseCase getExpenses;

  StreamSubscription? _sub;

  BudgetsCubit({
    required this.db,
    required this.getBudgets,
    required this.addOrUpdateBudget,
    required this.deleteBudget,
    required this.getCategories,
    required this.getExpenses,
  }) : super(BudgetsState.initial()) {
    _sub = db.changes.listen((_) => load());
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final budgets = await getBudgets();
      final categories = await getCategories();
      final expenses = await getExpenses();

      final now = DateTime.now();
      final startMonth = DateTime(now.year, now.month, 1);
      final endMonth = DateTime(now.year, now.month + 1, 0);
      final startYear = DateTime(now.year, 1, 1);
      final endYear = DateTime(now.year, 12, 31);

      double spentFor(int categoryId, BudgetPeriod period) {
        final rangeStart = period == BudgetPeriod.monthly
            ? startMonth
            : startYear;
        final rangeEnd = period == BudgetPeriod.monthly ? endMonth : endYear;

        return expenses
            .where((e) => e.categoryId == categoryId)
            .where(
              (e) =>
                  !e.date.isBefore(rangeStart) &&
                  !e.date.isAfter(rangeEnd.add(const Duration(days: 1))),
            )
            .fold<double>(0, (s, e) => s + e.amount);
      }

      final items = budgets.map((b) {
        final cat = categories.firstWhere(
          (c) => c.id == b.categoryId,
          orElse: () => const _CategoryFallback(),
        );
        final spent = spentFor(b.categoryId, b.period);
        final percent = b.amount > 0 ? (spent / b.amount * 100) : 0;
        final exceeded = spent > b.amount;
        return BudgetItem(
          budget: b,
          category: cat,
          spent: spent,
          percent: percent.toDouble(),
          exceeded: exceeded,
        );
      }).toList()..sort((a, b) => a.category.name.compareTo(b.category.name));

      emit(
        state.copyWith(
          loading: false,
          items: items,
          categories: categories,
          error: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> save(Budget budget) => addOrUpdateBudget(budget);

  Future<void> remove(int id) => deleteBudget(id);

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}

class _CategoryFallback extends Category {
  const _CategoryFallback()
    : super(id: -1, name: 'N/A', color: 0xFF000000, iconName: 'category');
}
