import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/account.dart';
import '../cubit/accounts_cubit.dart';

class AddEditAccountScreen extends StatefulWidget {
  final Account? edit;
  const AddEditAccountScreen({super.key, this.edit});

  @override
  State<AddEditAccountScreen> createState() => _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends State<AddEditAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _balance;
  AccountType _type = AccountType.cash;

  @override
  void initState() {
    super.initState();
    final a = widget.edit;
    _name = TextEditingController(text: a?.name ?? '');
    _balance = TextEditingController(
      text: a != null ? a.initialBalance.toString() : '',
    );
    _type = a?.type ?? AccountType.cash;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.edit != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar Cuenta' : 'Nueva Cuenta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'El nombre es requerido'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AccountType>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Tipo',
                border: OutlineInputBorder(),
              ),
              items: AccountType.values
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(accountTypeLabel(t)),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _balance,
              decoration: const InputDecoration(
                labelText: 'Saldo Inicial',
                border: OutlineInputBorder(),
                prefixText: '\$',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'El saldo es requerido';
                final x = double.tryParse(v);
                if (x == null) return 'Debe ser un número válido';
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final account = Account(
                  id: widget.edit?.id ?? 0,
                  name: _name.text.trim(),
                  type: _type,
                  initialBalance: double.parse(_balance.text),
                );

                try {
                  await context.read<AccountsCubit>().save(account);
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
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }
}
