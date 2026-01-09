import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui/icon_mapper.dart';
import '../../domain/entities/category.dart';
import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';

class AddEditCategoryScreen extends StatefulWidget {
  final CategoryItem? edit;
  const AddEditCategoryScreen({super.key, this.edit});

  @override
  State<AddEditCategoryScreen> createState() => _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends State<AddEditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _budget;

  int _color = 0xFF4CAF50;
  String _icon = 'category';

  final List<int> _colors = const [
    0xFF4CAF50,
    0xFF2196F3,
    0xFF9C27B0,
    0xFFFF9800,
    0xFFF44336,
    0xFF00BCD4,
    0xFFE91E63,
    0xFF795548,
  ];

  final List<String> _icons = const [
    'restaurant',
    'directions_car',
    'movie',
    'shopping_cart',
    'home',
    'fitness_center',
    'local_hospital',
    'school',
    'work',
    'category',
  ];

  @override
  void initState() {
    super.initState();
    final edit = widget.edit;
    _name = TextEditingController(text: edit?.category.name ?? '');
    _budget = TextEditingController(
      text: edit != null ? edit.monthlyBudget.toString() : '0',
    );

    _color = edit?.category.color ?? _color;
    _icon = edit?.category.iconName ?? _icon;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.edit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Categoría' : 'Nueva Categoría'),
      ),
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
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'El nombre es requerido';
                if (v.trim().length < 2) return 'Mínimo 2 caracteres';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _budget,
              decoration: const InputDecoration(
                labelText: 'Presupuesto Mensual',
                border: OutlineInputBorder(),
                prefixText: '\$',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'El presupuesto es requerido';
                final x = double.tryParse(v);
                if (x == null || x < 0) return 'Debe ser un número válido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Color',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _colors
                  .map(
                    (c) => GestureDetector(
                      onTap: () => setState(() => _color = c),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: c == _color
                                ? Colors.black
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Icono',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _icons
                  .map(
                    (i) => GestureDetector(
                      onTap: () => setState(() => _icon = i),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: i == _icon ? Colors.blue : Colors.grey,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(iconFromName(i)),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final monthly = double.parse(_budget.text);
                final category = Category(
                  id: widget.edit?.category.id ?? 0,
                  name: _name.text.trim(),
                  color: _color,
                  iconName: _icon,
                );

                try {
                  await context.read<CategoriesCubit>().saveCategory(
                    category: category,
                    monthlyBudget: monthly,
                  );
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
    _budget.dispose();
    super.dispose();
  }
}
