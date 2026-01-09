import 'package:equatable/equatable.dart';

import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/budget.dart';

class BudgetItem extends Equatable {
  final Budget budget;
  final Category category;
  final double spent;
  final double percent; // 0..100
  final bool exceeded;

  const BudgetItem({
    required this.budget,
    required this.category,
    required this.spent,
    required this.percent,
    required this.exceeded,
  });

  @override
  List<Object?> get props => [budget, category, spent, percent, exceeded];
}

class BudgetsState extends Equatable {
  final bool loading;
  final String? error;
  final List<BudgetItem> items;
  final List<Category> categories;

  const BudgetsState({
    required this.loading,
    required this.error,
    required this.items,
    required this.categories,
  });

  factory BudgetsState.initial() => const BudgetsState(
    loading: false,
    error: null,
    items: [],
    categories: [],
  );

  BudgetsState copyWith({
    bool? loading,
    String? error,
    List<BudgetItem>? items,
    List<Category>? categories,
  }) {
    return BudgetsState(
      loading: loading ?? this.loading,
      error: error,
      items: items ?? this.items,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [loading, error, items, categories];
}
