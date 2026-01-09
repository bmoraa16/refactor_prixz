import 'package:equatable/equatable.dart';

import '../../../accounts/domain/entities/account.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_filters.dart';

class ExpensesState extends Equatable {
  final bool loading;
  final String? error;
  final List<Expense> all;
  final List<Expense> visible;
  final ExpenseFilters filters;

  final List<Category> categories;
  final List<Account> accounts;

  const ExpensesState({
    required this.loading,
    required this.error,
    required this.all,
    required this.visible,
    required this.filters,
    required this.categories,
    required this.accounts,
  });

  factory ExpensesState.initial() => const ExpensesState(
    loading: false,
    error: null,
    all: [],
    visible: [],
    filters: ExpenseFilters(),
    categories: [],
    accounts: [],
  );

  ExpensesState copyWith({
    bool? loading,
    String? error,
    List<Expense>? all,
    List<Expense>? visible,
    ExpenseFilters? filters,
    List<Category>? categories,
    List<Account>? accounts,
  }) {
    return ExpensesState(
      loading: loading ?? this.loading,
      error: error,
      all: all ?? this.all,
      visible: visible ?? this.visible,
      filters: filters ?? this.filters,
      categories: categories ?? this.categories,
      accounts: accounts ?? this.accounts,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    error,
    all,
    visible,
    filters,
    categories,
    accounts,
  ];
}
