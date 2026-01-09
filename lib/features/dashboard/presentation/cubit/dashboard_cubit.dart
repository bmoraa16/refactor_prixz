import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/in_memory_database.dart';
import '../../domain/usecases/export_data_use_case.dart';
import '../../domain/usecases/get_monthly_dashboard_use_case.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final InMemoryDatabase db;
  final GetMonthlyDashboardUseCase getMonthlyDashboard;
  final ExportDataUseCase exportData;

  StreamSubscription? _sub;

  DashboardCubit({
    required this.db,
    required this.getMonthlyDashboard,
    required this.exportData,
  }) : super(DashboardState.initial()) {
    _sub = db.changes.listen((_) => load());
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final summary = await getMonthlyDashboard();
      emit(state.copyWith(loading: false, summary: summary, error: null));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<String> export() => exportData();

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
