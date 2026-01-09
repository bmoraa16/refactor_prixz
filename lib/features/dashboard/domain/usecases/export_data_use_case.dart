import 'dart:convert';

import '../../../accounts/domain/repositories/accounts_repository.dart';
import '../../../budgets/domain/repositories/budgets_repository.dart';
import '../../../categories/domain/repositories/categories_repository.dart';
import '../../../expenses/domain/repositories/expenses_repository.dart';

class ExportDataUseCase {
  final ExpensesRepository expensesRepository;
  final CategoriesRepository categoriesRepository;
  final AccountsRepository accountsRepository;
  final BudgetsRepository budgetsRepository;

  ExportDataUseCase({
    required this.expensesRepository,
    required this.categoriesRepository,
    required this.accountsRepository,
    required this.budgetsRepository,
  });

  Future<String> call() async {
    final expenses = await expensesRepository.getAll();
    final categories = await categoriesRepository.getAll();
    final accounts = await accountsRepository.getAll();
    final budgets = await budgetsRepository.getAll();

    final data = {
      'gastos': expenses.map((e) => e.toJson()).toList(),
      'categorias': categories.map((c) => c.toJson()).toList(),
      'cuentas': accounts.map((a) => a.toJson()).toList(),
      'presupuestos': budgets.map((b) => b.toJson()).toList(),
    };

    return jsonEncode(data);
  }
}
