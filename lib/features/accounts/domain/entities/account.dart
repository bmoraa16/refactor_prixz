import 'package:equatable/equatable.dart';

enum AccountType { cash, card, bank }

class Account extends Equatable {
  final int id; // 0 = nuevo
  final String name;
  final AccountType type;
  final double initialBalance;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
  });

  Account copyWith({
    int? id,
    String? name,
    AccountType? type,
    double? initialBalance,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': name,
    'tipo': type.name,
    'saldo': initialBalance,
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: (json['id'] as num).toInt(),
    name: json['nombre'] as String,
    type: AccountType.values.firstWhere(
      (t) => t.name == (json['tipo'] as String),
    ),
    initialBalance: (json['saldo'] as num).toDouble(),
  );

  @override
  List<Object?> get props => [id, name, type, initialBalance];
}

String accountTypeLabel(AccountType t) {
  switch (t) {
    case AccountType.cash:
      return 'EFECTIVO';
    case AccountType.card:
      return 'TARJETA';
    case AccountType.bank:
      return 'BANCO';
  }
}
