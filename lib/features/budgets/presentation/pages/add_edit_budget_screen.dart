import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/budget.dart';
import '../cubit/budgets_cubit.dart';

class AddEditBudgetScreen extends StatefulWidget {
  final Budget? edit;
  const AddEditBudgetScreen({super.key, this.edit});

  @override
  State<AddEditBudgetScreen> createState() => _AddEditBudgetScreenState();
}

class _AddEditBudgetScreenState extends State<AddEditBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;

  int? _categoryId;
  BudgetPeriod _period = BudgetPeriod.monthly;

  @override
  void initState() {
    super.initState();
    final b = widget.edit;
    _amount = TextEditingController(text: b != null ? b.amount.toString() : '');
    _categoryId = b?.categoryId;
    _period = b?.period ?? BudgetPeriod.monthly;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BudgetsCubit>().state;
    final isEdit = widget.edit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Presupuesto' : 'Nuevo Presupuesto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              value: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              items: state.categories
                  .map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _categoryId = v),
              validator: (v) => v == null ? 'Selecciona una categoría' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              decoration: const InputDecoration(
                labelText: 'Monto',
                border: OutlineInputBorder(),
                prefixText: '\$',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'El monto es requerido';
                final x = double.tryParse(v);
                if (x == null || x <= 0) return 'Debe ser mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BudgetPeriod>(
              value: _period,
              decoration: const InputDecoration(
                labelText: 'Período',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: BudgetPeriod.monthly,
                  child: Text('MENSUAL'),
                ),
                DropdownMenuItem(
                  value: BudgetPeriod.yearly,
                  child: Text('ANUAL'),
                ),
              ],
              onChanged: (v) => setState(() => _period = v!),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final budget = Budget(
                  id: widget.edit?.id ?? 0,
                  categoryId: _categoryId!,
                  amount: double.parse(_amount.text),
                  period: _period,
                );

                try {
                  await context.read<BudgetsCubit>().save(budget);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }
}
