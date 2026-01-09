import 'package:get_it/get_it.dart';

import '../data/in_memory_database.dart';

// Shell
import '../../features/shell/presentation/cubit/navigation_cubit.dart';

// Expenses
import '../../features/expenses/data/datasources/expenses_local_datasource.dart';
import '../../features/expenses/data/repositories/expenses_repository_impl.dart';
import '../../features/expenses/domain/repositories/expenses_repository.dart';
import '../../features/expenses/domain/usecases/add_or_update_expense_use_case.dart';
import '../../features/expenses/domain/usecases/delete_expense_use_case.dart';
import '../../features/expenses/domain/usecases/get_expenses_use_case.dart';
import '../../features/expenses/presentation/cubit/expenses_cubit.dart';

// Categories
import '../../features/categories/data/datasources/categories_local_datasource.dart';
import '../../features/categories/data/repositories/categories_repository_impl.dart';
import '../../features/categories/domain/repositories/categories_repository.dart';
import '../../features/categories/domain/usecases/add_or_update_category_use_case.dart';
import '../../features/categories/domain/usecases/delete_category_use_case.dart';
import '../../features/categories/domain/usecases/get_categories_use_case.dart';
import '../../features/categories/presentation/cubit/categories_cubit.dart';

// Accounts
import '../../features/accounts/data/datasources/accounts_local_datasource.dart';
import '../../features/accounts/data/repositories/accounts_repository_impl.dart';
import '../../features/accounts/domain/repositories/accounts_repository.dart';
import '../../features/accounts/domain/usecases/add_or_update_account_use_case.dart';
import '../../features/accounts/domain/usecases/delete_account_use_case.dart';
import '../../features/accounts/domain/usecases/get_accounts_use_case.dart';
import '../../features/accounts/presentation/cubit/accounts_cubit.dart';

// Budgets
import '../../features/budgets/data/datasources/budgets_local_datasource.dart';
import '../../features/budgets/data/repositories/budgets_repository_impl.dart';
import '../../features/budgets/domain/repositories/budgets_repository.dart';
import '../../features/budgets/domain/usecases/add_or_update_budget_use_case.dart';
import '../../features/budgets/domain/usecases/delete_budget_use_case.dart';
import '../../features/budgets/domain/usecases/get_budgets_use_case.dart';
import '../../features/budgets/presentation/cubit/budgets_cubit.dart';

// Dashboard
import '../../features/dashboard/domain/usecases/export_data_use_case.dart';
import '../../features/dashboard/domain/usecases/get_monthly_dashboard_use_case.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  // Core DB (in-memory, seeded)
  getIt.registerLazySingleton<InMemoryDatabase>(() => InMemoryDatabase());

  // Shell
  getIt.registerFactory(() => NavigationCubit());

  // DataSources
  getIt.registerLazySingleton<ExpensesLocalDataSource>(
    () => ExpensesLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<CategoriesLocalDataSource>(
    () => CategoriesLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<AccountsLocalDataSource>(
    () => AccountsLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<BudgetsLocalDataSource>(
    () => BudgetsLocalDataSourceImpl(getIt()),
  );

  // Repositories
  getIt.registerLazySingleton<ExpensesRepository>(
    () => ExpensesRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<CategoriesRepository>(
    () => CategoriesRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<AccountsRepository>(
    () => AccountsRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<BudgetsRepository>(
    () => BudgetsRepositoryImpl(getIt()),
  );

  // UseCases - Expenses
  getIt.registerLazySingleton(() => GetExpensesUseCase(getIt()));
  getIt.registerLazySingleton(() => AddOrUpdateExpenseUseCase(getIt()));
  getIt.registerLazySingleton(() => DeleteExpenseUseCase(getIt()));

  // UseCases - Categories
  getIt.registerLazySingleton(() => GetCategoriesUseCase(getIt()));
  getIt.registerLazySingleton(() => AddOrUpdateCategoryUseCase(getIt()));
  getIt.registerLazySingleton(
    () => DeleteCategoryUseCase(
      categoriesRepository: getIt(),
      expensesRepository: getIt(),
    ),
  );

  // UseCases - Accounts
  getIt.registerLazySingleton(() => GetAccountsUseCase(getIt()));
  getIt.registerLazySingleton(() => AddOrUpdateAccountUseCase(getIt()));
  getIt.registerLazySingleton(
    () => DeleteAccountUseCase(
      accountsRepository: getIt(),
      expensesRepository: getIt(),
    ),
  );

  // UseCases - Budgets
  getIt.registerLazySingleton(() => GetBudgetsUseCase(getIt()));
  getIt.registerLazySingleton(() => AddOrUpdateBudgetUseCase(getIt()));
  getIt.registerLazySingleton(() => DeleteBudgetUseCase(getIt()));

  // UseCases - Dashboard
  getIt.registerLazySingleton(
    () => GetMonthlyDashboardUseCase(
      expensesRepository: getIt(),
      categoriesRepository: getIt(),
      budgetsRepository: getIt(),
    ),
  );
  getIt.registerLazySingleton(
    () => ExportDataUseCase(
      expensesRepository: getIt(),
      categoriesRepository: getIt(),
      accountsRepository: getIt(),
      budgetsRepository: getIt(),
    ),
  );

  // Cubits
  getIt.registerFactory(
    () => ExpensesCubit(
      db: getIt(),
      getExpenses: getIt(),
      addOrUpdateExpense: getIt(),
      deleteExpense: getIt(),
      getCategories: getIt(),
      getAccounts: getIt(),
    ),
  );

  getIt.registerFactory(
    () => CategoriesCubit(
      db: getIt(),
      getCategories: getIt(),
      addOrUpdateCategory: getIt(),
      deleteCategory: getIt(),
      getExpenses: getIt(),
      getBudgets: getIt(),
      addOrUpdateBudget: getIt(),
      deleteBudget: getIt(),
    ),
  );

  getIt.registerFactory(
    () => AccountsCubit(
      db: getIt(),
      getAccounts: getIt(),
      addOrUpdateAccount: getIt(),
      deleteAccount: getIt(),
      getExpenses: getIt(),
    ),
  );

  getIt.registerFactory(
    () => BudgetsCubit(
      db: getIt(),
      getBudgets: getIt(),
      addOrUpdateBudget: getIt(),
      deleteBudget: getIt(),
      getCategories: getIt(),
      getExpenses: getIt(),
    ),
  );

  getIt.registerFactory(
    () => DashboardCubit(
      db: getIt(),
      getMonthlyDashboard: getIt(),
      exportData: getIt(),
    ),
  );
}
