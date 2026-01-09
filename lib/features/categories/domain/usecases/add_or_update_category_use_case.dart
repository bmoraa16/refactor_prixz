import '../entities/category.dart';
import '../repositories/categories_repository.dart';

class AddOrUpdateCategoryUseCase {
  final CategoriesRepository repo;
  AddOrUpdateCategoryUseCase(this.repo);

  Future<Category> call(Category category) async {
    if (category.name.trim().length < 2) {
      throw Exception('El nombre debe tener al menos 2 caracteres');
    }
    return repo.upsert(category);
  }
}
