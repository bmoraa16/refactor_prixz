import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final int id; // 0 = nuevo
  final String description;
  final double amount;
  final DateTime date;
  final int categoryId;
  final int accountId;
  final List<String> tags;

  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.accountId,
    required this.tags,
  });

  Expense copyWith({
    int? id,
    String? description,
    double? amount,
    DateTime? date,
    int? categoryId,
    int? accountId,
    List<String>? tags,
  }) {
    return Expense(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'descripcion': description,
    'monto': amount,
    'fecha': date.toIso8601String(),
    'categoriaId': categoryId,
    'cuentaId': accountId,
    'etiquetas': tags,
  };

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: (json['id'] as num).toInt(),
      description: json['descripcion'] as String,
      amount: (json['monto'] as num).toDouble(),
      date: DateTime.parse(json['fecha'] as String),
      categoryId: (json['categoriaId'] as num).toInt(),
      accountId: (json['cuentaId'] as num).toInt(),
      tags: (json['etiquetas'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    description,
    amount,
    date,
    categoryId,
    accountId,
    tags,
  ];
}
