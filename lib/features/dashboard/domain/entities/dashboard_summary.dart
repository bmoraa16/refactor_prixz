import 'package:equatable/equatable.dart';

class BudgetAlert extends Equatable {
  final int categoryId;
  final String categoryName;
  final double spent;
  final double budget;

  const BudgetAlert({
    required this.categoryId,
    required this.categoryName,
    required this.spent,
    required this.budget,
  });

  @override
  List<Object?> get props => [categoryId, categoryName, spent, budget];
}

class DashboardSummary extends Equatable {
  final double totalMonth;
  final Map<int, double> spentByCategory;
  final List<BudgetAlert> alerts;

  const DashboardSummary({
    required this.totalMonth,
    required this.spentByCategory,
    required this.alerts,
  });

  @override
  List<Object?> get props => [totalMonth, spentByCategory, alerts];
}
