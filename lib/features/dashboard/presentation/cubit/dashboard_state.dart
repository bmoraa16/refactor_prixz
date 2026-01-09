import 'package:equatable/equatable.dart';
import '../../domain/entities/dashboard_summary.dart';

class DashboardState extends Equatable {
  final bool loading;
  final String? error;
  final DashboardSummary? summary;

  const DashboardState({
    required this.loading,
    required this.error,
    required this.summary,
  });

  factory DashboardState.initial() =>
      const DashboardState(loading: false, error: null, summary: null);

  DashboardState copyWith({
    bool? loading,
    String? error,
    DashboardSummary? summary,
  }) {
    return DashboardState(
      loading: loading ?? this.loading,
      error: error,
      summary: summary ?? this.summary,
    );
  }

  @override
  List<Object?> get props => [loading, error, summary];
}
