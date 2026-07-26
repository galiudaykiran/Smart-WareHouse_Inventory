import '../models/category.dart';
import '../services/category_service.dart';

class CategoryRepository {
  final CategoryService _service = CategoryService();

  /// Get All Categories
  Future<List<Category>> getCategories() {
    return _service.getCategories();
  }

  /// Add Category
  Future<Category> addCategory(Category category) {
    return _service.addCategory(category);
  }

  /// Update Category
  Future<Category> updateCategory(Category category) {
    return _service.updateCategory(category);
  }

  /// Delete Category
  Future<void> deleteCategory(int id) {
    return _service.deleteCategory(id);
  }
}