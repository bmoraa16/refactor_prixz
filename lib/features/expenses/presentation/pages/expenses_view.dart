import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../accounts/domain/entities/account.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import 'add_edit_expense_screen.dart';

class ExpensesView extends StatelessWidget {
  const ExpensesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpensesCubit, ExpensesState>(
      builder: (context, state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar gastos...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: context.read<ExpensesCubit>().setSearch,
              ),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            Expanded(
              child: state.visible.isEmpty
                  ? const Center(child: Text('No hay gastos'))
                  : ListView.builder(
                      itemCount: state.visible.length,
                      itemBuilder: (_, i) {
                        final Expense e = state.visible[i];
                        final Category cat = state.categories.firstWhere(
                          (c) => c.id == e.categoryId,
                          orElse: () => const _CategoryFallback(),
                        );
                        final Account acc = state.accounts.firstWhere(
                          (a) => a.id == e.accountId,
                          orElse: () => const _AccountFallback(),
                        );

                        return Card(
                          child: ListTile(
                            title: Text(e.description),
                            subtitle: Text(
                              '${cat.name} • ${acc.name} • ${e.date.day}/${e.date.month}/${e.date.year}',
                            ),
                            trailing: Text(
                              '\$${e.amount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditExpenseScreen(edit: e),
                                ),
                              );
                            },
                            onLongPress: () => _confirmDelete(context, e.id),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar'),
        content: const Text('¿Estás seguro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<ExpensesCubit>().remove(id);
    }
  }
}

class _CategoryFallback extends Category {
  const _CategoryFallback()
    : super(id: -1, name: 'N/A', color: 0xFF000000, iconName: 'category');
}

class _AccountFallback extends Account {
  const _AccountFallback()
    : super(id: -1, name: 'N/A', type: AccountType.cash, initialBalance: 0);
}
