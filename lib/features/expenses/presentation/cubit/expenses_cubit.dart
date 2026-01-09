import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/in_memory_database.dart';
import '../../../accounts/domain/usecases/get_accounts_use_case.dart';
import '../../../categories/domain/usecases/get_categories_use_case.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_filters.dart';
import '../../domain/usecases/add_or_update_expense_use_case.dart';
import '../../domain/usecases/delete_expense_use_case.dart';
import '../../domain/usecases/get_expenses_use_case.dart';
import 'expenses_state.dart';

class ExpensesCubit extends Cubit<ExpensesState> {
  final InMemoryDatabase db;
  final GetExpensesUseCase getExpenses;
  final AddOrUpdateExpenseUseCase addOrUpdateExpense;
  final DeleteExpenseUseCase deleteExpense;
  final GetCategoriesUseCase getCategories;
  final GetAccountsUseCase getAccounts;

  StreamSubscription? _sub;

  ExpensesCubit({
    required this.db,
    required this.getExpenses,
    required this.addOrUpdateExpense,
    required this.deleteExpense,
    required this.getCategories,
    required this.getAccounts,
  }) : super(ExpensesState.initial()) {
    _sub = db.changes.listen((_) => load());
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final expenses = await getExpenses();
      final cats = await getCategories();
      final accs = await getAccounts();
      final visible = state.filters.apply(expenses);

      emit(
        state.copyWith(
          loading: false,
          all: expenses,
          visible: visible,
          categories: cats,
          accounts: accs,
          error: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  void setSearch(String query) {
    final f = state.filters.copyWith(query: query);
    emit(state.copyWith(filters: f, visible: f.apply(state.all), error: null));
  }

  void setFilters(ExpenseFilters filters) {
    emit(
      state.copyWith(
        filters: filters,
        visible: filters.apply(state.all),
        error: null,
      ),
    );
  }

  void clearFilters() {
    const f = ExpenseFilters();
    emit(state.copyWith(filters: f, visible: f.apply(state.all), error: null));
  }

  Future<void> remove(int id) async {
    try {
      await deleteExpense(id);
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> save(Expense expense) async {
    await addOrUpdateExpense(expense);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
