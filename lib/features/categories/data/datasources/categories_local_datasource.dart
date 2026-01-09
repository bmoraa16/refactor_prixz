import '../../../../core/data/in_memory_database.dart';
import '../../domain/entities/category.dart';

abstract interface class CategoriesLocalDataSource {
  Future<List<Category>> getAll();
  Future<Category> upsert(Category category);
  Future<void> delete(int id);
}

class CategoriesLocalDataSourceImpl implements CategoriesLocalDataSource {
  final InMemoryDatabase db;
  CategoriesLocalDataSourceImpl(this.db);

  @override
  Future<List<Category>> getAll() async => List.unmodifiable(db.categories);

  @override
  Future<Category> upsert(Category category) async {
    if (category.id == 0) {
      final created = category.copyWith(id: db.nextCategoryId());
      db.categories.add(created);
      db.notify();
      return created;
    }
    final idx = db.categories.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      db.categories[idx] = category;
    } else {
      db.categories.add(category);
    }
    db.notify();
    return category;
  }

  @override
  Future<void> delete(int id) async {
    db.categories.removeWhere((c) => c.id == id);
    db.notify();
  }
}
