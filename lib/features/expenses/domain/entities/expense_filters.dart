import 'package:equatable/equatable.dart';
import 'expense.dart';

class ExpenseFilters extends Equatable {
  final String query;
  final int? categoryId;
  final int? accountId;
  final DateTime? start;
  final DateTime? end;
  final double? minAmount;
  final double? maxAmount;

  const ExpenseFilters({
    this.query = '',
    this.categoryId,
    this.accountId,
    this.start,
    this.end,
    this.minAmount,
    this.maxAmount,
  });

  List<Expense> apply(List<Expense> input) {
    final q = query.trim().toLowerCase();

    final filtered = input.where((e) {
      if (q.isNotEmpty && !e.description.toLowerCase().contains(q))
        return false;
      if (categoryId != null && e.categoryId != categoryId) return false;
      if (accountId != null && e.accountId != accountId) return false;

      if (start != null && e.date.isBefore(start!)) return false;
      if (end != null && e.date.isAfter(end!.add(const Duration(days: 1))))
        return false;

      if (minAmount != null && e.amount < minAmount!) return false;
      if (maxAmount != null && e.amount > maxAmount!) return false;

      return true;
    }).toList();

    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  ExpenseFilters copyWith({
    String? query,
    int? categoryId,
    int? accountId,
    DateTime? start,
    DateTime? end,
    double? minAmount,
    double? maxAmount,
  }) {
    return ExpenseFilters(
      query: query ?? this.query,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      start: start ?? this.start,
      end: end ?? this.end,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
    );
  }

  @override
  List<Object?> get props => [
    query,
    categoryId,
    accountId,
    start,
    end,
    minAmount,
    maxAmount,
  ];
}
