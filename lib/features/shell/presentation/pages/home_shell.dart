import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:internal_test/exercises/screen_a/ui/screen_a.dart';
import 'package:internal_test/features/accounts/presentation/pages/accounts_view.dart';
import 'package:internal_test/features/accounts/presentation/pages/add_edit_account_screen.dart';
import 'package:internal_test/features/budgets/presentation/pages/add_edit_budget_screen.dart';
import 'package:internal_test/features/budgets/presentation/pages/budgets_view.dart';
import 'package:internal_test/features/categories/presentation/pages/add_edit_category_screen.dart';
import 'package:internal_test/features/categories/presentation/pages/categories_view.dart';
import 'package:internal_test/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:internal_test/features/dashboard/presentation/pages/dashboard_view.dart';
import 'package:internal_test/features/expenses/domain/entities/expense_filters.dart';
import 'package:internal_test/features/expenses/presentation/cubit/expenses_cubit.dart';
import 'package:internal_test/features/expenses/presentation/pages/add_edit_expense_screen.dart';
import 'package:internal_test/features/expenses/presentation/pages/expenses_view.dart';

import '../cubit/navigation_cubit.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, index) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_title(index)),
            actions: _actions(context, index),
          ),
          body: IndexedStack(
            index: index,
            children: const [
              DashboardView(),
              ExpensesView(),
              CategoriesView(),
              AccountsView(),
              BudgetsView(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: index,
            onTap: (i) => context.read<NavigationCubit>().setIndex(i),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Gastos'),
              BottomNavigationBarItem(
                icon: Icon(Icons.category),
                label: 'Categorías',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_wallet),
                label: 'Cuentas',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.trending_up),
                label: 'Presupuestos',
              ),
            ],
          ),
          floatingActionButton: _fab(context, index),
        );
      },
    );
  }

  String _title(int index) {
    switch (index) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Gastos';
      case 2:
        return 'Categorías';
      case 3:
        return 'Cuentas';
      case 4:
        return 'Presupuestos';
      default:
        return 'App';
    }
  }

  List<Widget> _actions(BuildContext context, int index) {
    if (index == 0) {
      return [
        IconButton(
          icon: const Icon(Icons.download),
          onPressed: () async {
            final jsonString = await context.read<DashboardCubit>().export();
            if (!context.mounted) return;
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Datos Exportados'),
                content: SingleChildScrollView(
                  child: Text(jsonString, style: const TextStyle(fontSize: 10)),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.ads_click),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExerciseScreenA()),
            );
          },
        ),
      ];
    }

    if (index == 1) {
      return [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: () async {
            final cubit = context.read<ExpensesCubit>();
            final current = cubit.state.filters;
            final next = await _showFiltersDialog(context, current);
            if (next != null) cubit.setFilters(next);
          },
        ),
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => context.read<ExpensesCubit>().clearFilters(),
        ),
      ];
    }

    return const [];
  }

  Widget? _fab(BuildContext context, int index) {
    switch (index) {
      case 1:
        return FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditExpenseScreen()),
            );
          },
          child: const Icon(Icons.add),
        );
      case 2:
        return FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditCategoryScreen()),
            );
          },
          child: const Icon(Icons.add),
        );
      case 3:
        return FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditAccountScreen()),
            );
          },
          child: const Icon(Icons.add),
        );
      case 4:
        return FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditBudgetScreen()),
            );
          },
          child: const Icon(Icons.add),
        );
      default:
        return null;
    }
  }

  Future<ExpenseFilters?> _showFiltersDialog(
    BuildContext context,
    ExpenseFilters initial,
  ) async {
    int? cat = initial.categoryId;
    int? acc = initial.accountId;
    DateTime? start = initial.start;
    DateTime? end = initial.end;
    double? min = initial.minAmount;
    double? max = initial.maxAmount;

    final state = context.read<ExpensesCubit>().state;

    return showDialog<ExpenseFilters>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Filtros'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int?>(
                  value: cat,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    ...state.categories.map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ),
                  ],
                  onChanged: (v) => setDialogState(() => cat = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int?>(
                  value: acc,
                  decoration: const InputDecoration(labelText: 'Cuenta'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    ...state.accounts.map(
                      (a) => DropdownMenuItem(value: a.id, child: Text(a.name)),
                    ),
                  ],
                  onChanged: (v) => setDialogState(() => acc = v),
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: Text(
                    'Fecha Inicio: ${start != null ? "${start!.day}/${start!.month}/${start!.year}" : "Ninguna"}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setDialogState(() => start = picked);
                  },
                ),
                ListTile(
                  title: Text(
                    'Fecha Fin: ${end != null ? "${end!.day}/${end!.month}/${end!.year}" : "Ninguna"}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setDialogState(() => end = picked);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(labelText: 'Monto mínimo'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      setDialogState(() => min = double.tryParse(v)),
                ),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(labelText: 'Monto máximo'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      setDialogState(() => max = double.tryParse(v)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, const ExpenseFilters()),
              child: const Text('Limpiar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  ctx,
                  ExpenseFilters(
                    query: initial.query,
                    categoryId: cat,
                    accountId: acc,
                    start: start,
                    end: end,
                    minAmount: min,
                    maxAmount: max,
                  ),
                );
              },
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
  }
}
