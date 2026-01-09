import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui/icon_mapper.dart';
import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';
import 'add_edit_category_screen.dart';

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state.loading)
          return const Center(child: CircularProgressIndicator());
        if (state.items.isEmpty)
          return const Center(child: Text('No hay categorías'));

        return ListView.builder(
          itemCount: state.items.length,
          itemBuilder: (_, i) {
            final item = state.items[i];
            final c = item.category;

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(c.color),
                  child: Icon(iconFromName(c.iconName), color: Colors.white),
                ),
                title: Text(c.name),
                subtitle: Text(
                  'Gastos: \$${item.totalSpent.toStringAsFixed(2)}  •  Presupuesto mensual: \$${item.monthlyBudget.toStringAsFixed(2)}',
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
                            builder: (_) => AddEditCategoryScreen(edit: item),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _confirmDelete(context, c.id),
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
      try {
        await context.read<CategoriesCubit>().removeCategory(id);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }
}
