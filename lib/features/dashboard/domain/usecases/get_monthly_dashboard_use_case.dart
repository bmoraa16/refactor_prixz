// FILE: lib/features/dashboard/domain/usecases/get_monthly_dashboard_use_case.dart

import '../../../budgets/domain/entities/budget.dart';
import '../../../budgets/domain/repositories/budgets_repository.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/repositories/categories_repository.dart';
import '../../../expenses/domain/repositories/expenses_repository.dart';
import '../entities/dashboard_summary.dart';

class GetMonthlyDashboardUseCase {
  final ExpensesRepository expensesRepository;
  final CategoriesRepository categoriesRepository;
  final BudgetsRepository budgetsRepository;

  GetMonthlyDashboardUseCase({
    required this.expensesRepository,
    required this.categoriesRepository,
    required this.budgetsRepository,
  });

  Future<DashboardSummary> call() async {
    final expenses = await expensesRepository.getAll();
    final categories = await categoriesRepository.getAll();
    final budgets = await budgetsRepository.getAll();

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);

    final monthExpenses = expenses.where(
      (e) =>
          !e.date.isBefore(start) &&
          !e.date.isAfter(end.add(const Duration(days: 1))),
    );

    double total = 0;
    final Map<int, double> byCat = {};

    for (final e in monthExpenses) {
      total += e.amount;
      byCat[e.categoryId] = (byCat[e.categoryId] ?? 0) + e.amount;
    }

    final alerts = <BudgetAlert>[];
    final monthlyBudgets = budgets.where(
      (b) => b.period == BudgetPeriod.monthly,
    );

    for (final b in monthlyBudgets) {
      final spent = byCat[b.categoryId] ?? 0;
      if (spent > b.amount) {
        final cat = categories.firstWhere(
          (c) => c.id == b.categoryId,
          orElse: () => const _CategoryFallback(),
        );

        alerts.add(
          BudgetAlert(
            categoryId: b.categoryId,
            categoryName: cat.name,
            spent: spent,
            budget: b.amount,
          ),
        );
      }
    }

    return DashboardSummary(
      totalMonth: total,
      spentByCategory: byCat,
      alerts: alerts,
    );
  }
}

class _CategoryFallback extends Category {
  const _CategoryFallback()
    : super(
        id: -1,
        name: 'Desconocida',
        color: 0xFF000000,
        iconName: 'category',
      );
}
