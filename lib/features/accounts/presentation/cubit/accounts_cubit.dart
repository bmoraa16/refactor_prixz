import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/in_memory_database.dart';
import '../../../expenses/domain/usecases/get_expenses_use_case.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/add_or_update_account_use_case.dart';
import '../../domain/usecases/delete_account_use_case.dart';
import '../../domain/usecases/get_accounts_use_case.dart';
import 'accounts_state.dart';

class AccountsCubit extends Cubit<AccountsState> {
  final InMemoryDatabase db;
  final GetAccountsUseCase getAccounts;
  final AddOrUpdateAccountUseCase addOrUpdateAccount;
  final DeleteAccountUseCase deleteAccount;
  final GetExpensesUseCase getExpenses;

  StreamSubscription? _sub;

  AccountsCubit({
    required this.db,
    required this.getAccounts,
    required this.addOrUpdateAccount,
    required this.deleteAccount,
    required this.getExpenses,
  }) : super(AccountsState.initial()) {
    _sub = db.changes.listen((_) => load());
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final accs = await getAccounts();
      final expenses = await getExpenses();

      double balanceFor(Account a) {
        final spent = expenses
            .where((e) => e.accountId == a.id)
            .fold<double>(0, (s, e) => s + e.amount);
        return a.initialBalance - spent;
      }

      final items =
          accs
              .map(
                (a) => AccountItem(account: a, currentBalance: balanceFor(a)),
              )
              .toList()
            ..sort((a, b) => a.account.name.compareTo(b.account.name));

      emit(state.copyWith(loading: false, items: items, error: null));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> save(Account account) => addOrUpdateAccount(account);

  Future<void> remove(int accountId) => deleteAccount(accountId);

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
