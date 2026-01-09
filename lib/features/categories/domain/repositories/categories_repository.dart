import '../entities/category.dart';

abstract interface class CategoriesRepository {
  Future<List<Category>> getAll();
  Future<Category> upsert(Category category);
  Future<void> delete(int id);
}
