import '../../../expenses/domain/repositories/expenses_repository.dart';
import '../repositories/categories_repository.dart';

class DeleteCategoryUseCase {
  final CategoriesRepository categoriesRepository;
  final ExpensesRepository expensesRepository;

  DeleteCategoryUseCase({
    required this.categoriesRepository,
    required this.expensesRepository,
  });

  Future<void> call(int categoryId) async {
    final expenses = await expensesRepository.getAll();
    final hasExpenses = expenses.any((e) => e.categoryId == categoryId);
    if (hasExpenses)
      throw Exception('No se puede eliminar una categoría con gastos');
    await categoriesRepository.delete(categoryId);
  }
}
