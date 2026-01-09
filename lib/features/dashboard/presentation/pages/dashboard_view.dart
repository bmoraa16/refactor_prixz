import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/usecases/get_categories_use_case.dart';
import '../../../../core/di/injection.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/pie_chart_painter.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state.loading)
          return const Center(child: CircularProgressIndicator());

        final summary = state.summary;
        if (summary == null)
          return Center(child: Text(state.error ?? 'Sin datos'));

        return FutureBuilder<List<Category>>(
          future: getIt<GetCategoriesUseCase>().call(),
          builder: (context, snap) {
            final categories = snap.data ?? const <Category>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Gastos del Mes',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '\$${summary.totalMonth.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 32,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (summary.alerts.isNotEmpty) ...[
                    const Text(
                      '⚠️ Presupuestos Excedidos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...summary.alerts.map(
                      (a) => Card(
                        color: Colors.red.shade50,
                        child: ListTile(
                          title: Text(a.categoryName),
                          subtitle: Text(
                            'Gastado: \$${a.spent.toStringAsFixed(2)} / Presupuesto: \$${a.budget.toStringAsFixed(2)}',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  const Text(
                    'Distribución de Gastos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child: CustomPaint(
                      size: const Size(200, 200),
                      painter: PieChartPainter(
                        summary.spentByCategory,
                        categories,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
