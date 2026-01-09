import 'dart:async';

import '../../features/accounts/domain/entities/account.dart';
import '../../features/budgets/domain/entities/budget.dart';
import '../../features/categories/domain/entities/category.dart';
import '../../features/expenses/domain/entities/expense.dart';

class InMemoryDatabase {
  final List<Expense> expenses = [];
  final List<Category> categories = [];
  final List<Account> accounts = [];
  final List<Budget> budgets = [];

  int _expenseId = 1;
  int _categoryId = 1;
  int _accountId = 1;
  int _budgetId = 1;

  final StreamController<void> _changes = StreamController.broadcast();
  Stream<void> get changes => _changes.stream;

  InMemoryDatabase() {
    _seed();
  }

  void notify() => _changes.add(null);

  int nextExpenseId() => _expenseId++;
  int nextCategoryId() => _categoryId++;
  int nextAccountId() => _accountId++;
  int nextBudgetId() => _budgetId++;

  void _seed() {
    // Categorías
    final comida = Category(
      id: nextCategoryId(),
      name: 'Comida',
      color: 0xFF4CAF50,
      iconName: 'restaurant',
    );
    final transporte = Category(
      id: nextCategoryId(),
      name: 'Transporte',
      color: 0xFF2196F3,
      iconName: 'directions_car',
    );
    final entretenimiento = Category(
      id: nextCategoryId(),
      name: 'Entretenimiento',
      color: 0xFF9C27B0,
      iconName: 'movie',
    );

    categories.addAll([comida, transporte, entretenimiento]);

    // Cuentas
    final efectivo = Account(
      id: nextAccountId(),
      name: 'Efectivo',
      type: AccountType.cash,
      initialBalance: 10000,
    );
    final tarjeta = Account(
      id: nextAccountId(),
      name: 'Tarjeta Crédito',
      type: AccountType.card,
      initialBalance: 5000,
    );
    accounts.addAll([efectivo, tarjeta]);

    // Gastos
    expenses.addAll([
      Expense(
        id: nextExpenseId(),
        description: 'Almuerzo',
        amount: 1500,
        date: DateTime.now().subtract(const Duration(days: 2)),
        categoryId: comida.id,
        accountId: efectivo.id,
        tags: const ['trabajo'],
      ),
      Expense(
        id: nextExpenseId(),
        description: 'Uber',
        amount: 800,
        date: DateTime.now().subtract(const Duration(days: 1)),
        categoryId: transporte.id,
        accountId: tarjeta.id,
        tags: const [],
      ),
    ]);

    // Presupuestos (mensuales por categoría)
    budgets.addAll([
      Budget(
        id: nextBudgetId(),
        categoryId: comida.id,
        amount: 5000,
        period: BudgetPeriod.monthly,
      ),
      Budget(
        id: nextBudgetId(),
        categoryId: transporte.id,
        amount: 2000,
        period: BudgetPeriod.monthly,
      ),
      Budget(
        id: nextBudgetId(),
        categoryId: entretenimiento.id,
        amount: 3000,
        period: BudgetPeriod.monthly,
      ),
    ]);
  }
}
