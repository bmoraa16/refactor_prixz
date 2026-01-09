import 'package:equatable/equatable.dart';
import '../../domain/entities/category.dart';

class CategoryItem extends Equatable {
  final Category category;
  final double totalSpent;
  final double monthlyBudget;

  const CategoryItem({
    required this.category,
    required this.totalSpent,
    required this.monthlyBudget,
  });

  @override
  List<Object?> get props => [category, totalSpent, monthlyBudget];
}

class CategoriesState extends Equatable {
  final bool loading;
  final String? error;
  final List<CategoryItem> items;

  const CategoriesState({
    required this.loading,
    required this.error,
    required this.items,
  });

  factory CategoriesState.initial() =>
      const CategoriesState(loading: false, error: null, items: []);

  CategoriesState copyWith({
    bool? loading,
    String? error,
    List<CategoryItem>? items,
  }) {
    return CategoriesState(
      loading: loading ?? this.loading,
      error: error,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [loading, error, items];
}
