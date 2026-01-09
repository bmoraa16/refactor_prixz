import '../entities/category.dart';
import '../repositories/categories_repository.dart';

class GetCategoriesUseCase {
  final CategoriesRepository repo;
  GetCategoriesUseCase(this.repo);

  Future<List<Category>> call() => repo.getAll();
}
