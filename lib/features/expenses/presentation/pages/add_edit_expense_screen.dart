import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/expense.dart';
import '../cubit/expenses_cubit.dart';

class AddEditExpenseScreen extends StatefulWidget {
  final Expense? edit;
  const AddEditExpenseScreen({super.key, this.edit});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _desc;
  late final TextEditingController _amount;
  late DateTime _date;
  int? _categoryId;
  int? _accountId;
  final List<String> _tags = [];
  final _tagCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _desc = TextEditingController(text: e?.description ?? '');
    _amount = TextEditingController(text: e != null ? e.amount.toString() : '');
    _date = e?.date ?? DateTime.now();
    _categoryId = e?.categoryId;
    _accountId = e?.accountId;
    _tags.addAll(e?.tags ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ExpensesCubit>();
    final state = cubit.state;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.edit == null ? 'Nuevo Gasto' : 'Editar Gasto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _desc,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'La descripción es requerida';
                if (v.trim().length < 3) return 'Mínimo 3 caracteres';
                if (v.trim().length > 100) return 'Máximo 100 caracteres';
                return null;
              },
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
                final m = double.tryParse(v);
                if (m == null) return 'Debe ser un número válido';
                if (m <= 0) return 'Debe ser mayor a 0';
                if (m > 1000000) return 'Monto muy alto';
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Fecha'),
              subtitle: Text('${_date.day}/${_date.month}/${_date.year}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            const SizedBox(height: 16),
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
            DropdownButtonFormField<int>(
              value: _accountId,
              decoration: const InputDecoration(
                labelText: 'Cuenta',
                border: OutlineInputBorder(),
              ),
              items: state.accounts
                  .map(
                    (a) => DropdownMenuItem(value: a.id, child: Text(a.name)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _accountId = v),
              validator: (v) => v == null ? 'Selecciona una cuenta' : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Etiquetas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _tags
                  .map(
                    (t) => Chip(
                      label: Text(t),
                      onDeleted: () => setState(() => _tags.remove(t)),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nueva etiqueta',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    final txt = _tagCtrl.text.trim();
                    if (txt.isNotEmpty) {
                      setState(() {
                        _tags.add(txt);
                        _tagCtrl.clear();
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final exp = Expense(
                  id: widget.edit?.id ?? 0,
                  description: _desc.text.trim(),
                  amount: double.parse(_amount.text),
                  date: _date,
                  categoryId: _categoryId!,
                  accountId: _accountId!,
                  tags: List.unmodifiable(_tags),
                );

                try {
                  await context.read<ExpensesCubit>().save(exp);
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
    _desc.dispose();
    _amount.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }
}
