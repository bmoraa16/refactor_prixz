import '../../domain/entities/category.dart';
import '../../domain/repositories/categories_repository.dart';
import '../datasources/categories_local_datasource.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  final CategoriesLocalDataSource local;
  CategoriesRepositoryImpl(this.local);

  @override
  Future<void> delete(int id) => local.delete(id);

  @override
  Future<List<Category>> getAll() => local.getAll();

  @override
  Future<Category> upsert(Category category) => local.upsert(category);
}
