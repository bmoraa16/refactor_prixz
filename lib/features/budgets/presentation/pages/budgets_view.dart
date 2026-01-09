import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/budget.dart';
import '../cubit/budgets_cubit.dart';
import '../cubit/budgets_state.dart';
import 'add_edit_budget_screen.dart';

class BudgetsView extends StatelessWidget {
  const BudgetsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BudgetsCubit, BudgetsState>(
      builder: (context, state) {
        if (state.loading)
          return const Center(child: CircularProgressIndicator());
        if (state.items.isEmpty)
          return const Center(child: Text('No hay presupuestos'));

        return ListView.builder(
          itemCount: state.items.length,
          itemBuilder: (_, i) {
            final item = state.items[i];
            final b = item.budget;

            return Card(
              color: item.exceeded ? Colors.red.shade50 : null,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: item.exceeded ? Colors.red : Colors.green,
                  child: const Icon(Icons.trending_up, color: Colors.white),
                ),
                title: Text(item.category.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Período: ${b.period == BudgetPeriod.monthly ? "MENSUAL" : "ANUAL"}',
                    ),
                    Text('Presupuesto: \$${b.amount.toStringAsFixed(2)}'),
                    Text(
                      'Gastado: \$${item.spent.toStringAsFixed(2)} (${item.percent.toStringAsFixed(1)}%)',
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: item.percent > 100 ? 1 : (item.percent / 100),
                      color: item.exceeded ? Colors.red : Colors.green,
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddEditBudgetScreen(edit: b),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _confirmDelete(context, b.id),
                    ),
                  ],
                ),
              ),
            );
          },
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
      await context.read<BudgetsCubit>().remove(id);
    }
  }
}
