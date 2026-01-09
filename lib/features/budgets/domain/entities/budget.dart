import 'package:equatable/equatable.dart';

enum BudgetPeriod { monthly, yearly }

class Budget extends Equatable {
  final int id; // 0 = nuevo
  final int categoryId;
  final double amount;
  final BudgetPeriod period;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.period,
  });

  Budget copyWith({
    int? id,
    int? categoryId,
    double? amount,
    BudgetPeriod? period,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      period: period ?? this.period,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'categoriaId': categoryId,
    'monto': amount,
    'periodo': period.name,
  };

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
    id: (json['id'] as num).toInt(),
    categoryId: (json['categoriaId'] as num).toInt(),
    amount: (json['monto'] as num).toDouble(),
    period: BudgetPeriod.values.firstWhere(
      (p) => p.name == (json['periodo'] as String),
    ),
  );

  @override
  List<Object?> get props => [id, categoryId, amount, period];
}
