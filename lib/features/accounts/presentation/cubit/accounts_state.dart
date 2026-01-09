import 'package:equatable/equatable.dart';
import '../../domain/entities/account.dart';

class AccountItem extends Equatable {
  final Account account;
  final double currentBalance;

  const AccountItem({required this.account, required this.currentBalance});

  @override
  List<Object?> get props => [account, currentBalance];
}

class AccountsState extends Equatable {
  final bool loading;
  final String? error;
  final List<AccountItem> items;

  const AccountsState({
    required this.loading,
    required this.error,
    required this.items,
  });

  factory AccountsState.initial() =>
      const AccountsState(loading: false, error: null, items: []);

  AccountsState copyWith({
    bool? loading,
    String? error,
    List<AccountItem>? items,
  }) {
    return AccountsState(
      loading: loading ?? this.loading,
      error: error,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [loading, error, items];
}
