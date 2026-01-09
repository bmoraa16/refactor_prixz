import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart';

import '../../domain/entities/expense_filters.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import 'add_edit_expense_screen.dart';

class ExpensesListScreen extends StatelessWidget {
  const ExpensesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpensesCubit, ExpensesState>(
      builder: (context, state) {
        if (state.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Gastos'),
            actions: [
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
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditExpenseScreen()),
              );
            },
            child: const Icon(Icons.add),
          ),
          body: Column(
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
                          final e = state.visible[i];

                          final cat = state.categories.firstWhereOrNull(
                            (c) => c.id == e.categoryId,
                          );
                          final acc = state.accounts.firstWhereOrNull(
                            (a) => a.id == e.accountId,
                          );

                          final catName = cat?.name ?? 'N/A';
                          final accName = acc?.name ?? 'N/A';

                          // ✅ Recupera el color visual como en tu app original
                          // Ajusta "cat.color" si tu entidad usa otro nombre.
                          final catColor = cat != null
                              ? Color(cat.color) // <- int ARGB
                              : const Color(0xFF000000);

                          return Card(
                            // ✅ Evita el “tinte” raro de Material 3
                            surfaceTintColor: Colors.transparent,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(backgroundColor: catColor),
                              title: Text(e.description),
                              subtitle: Text(
                                '$catName • $accName • ${e.date.day}/${e.date.month}/${e.date.year}',
                              ),
                              trailing: Text(
                                '\$${e.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddEditExpenseScreen(edit: e),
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
          ),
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
