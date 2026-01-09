import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'features/shell/presentation/cubit/navigation_cubit.dart';
import 'features/shell/presentation/pages/home_shell.dart';

import 'features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'features/expenses/presentation/cubit/expenses_cubit.dart';
import 'features/categories/presentation/cubit/categories_cubit.dart';
import 'features/accounts/presentation/cubit/accounts_cubit.dart';
import 'features/budgets/presentation/cubit/budgets_cubit.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<NavigationCubit>()),

        BlocProvider(create: (_) => getIt<DashboardCubit>()..load()),
        BlocProvider(create: (_) => getIt<ExpensesCubit>()..load()),
        BlocProvider(create: (_) => getIt<CategoriesCubit>()..load()),
        BlocProvider(create: (_) => getIt<AccountsCubit>()..load()),
        BlocProvider(create: (_) => getIt<BudgetsCubit>()..load()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Gestión de Gastos',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const HomeShell(),
      ),
    );
  }
}
