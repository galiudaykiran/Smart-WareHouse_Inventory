import 'package:flutter/material.dart';

import '../models/category.dart';
import '../repository/category_repository.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();

  List<Category> _categories = [];

  bool _isLoading = false;

  List<Category> get categories => _categories;

  bool get isLoading => _isLoading;

  /// Get All Categories
  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _repository.getCategories();
    } catch (e) {
      debugPrint("Fetch Categories Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Add Category
  Future<bool> addCategory(Category category) async {
    try {
      final newCategory = await _repository.addCategory(category);

      _categories.add(newCategory);

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("Add Category Error: $e");
      return false;
    }
  }

  /// Update Category
  Future<bool> updateCategory(Category category) async {
    try {
      final updatedCategory =
      await _repository.updateCategory(category);

      final index =
      _categories.indexWhere((c) => c.id == category.id);

      if (index != -1) {
        _categories[index] = updatedCategory;
      }

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("Update Category Error: $e");
      return false;
    }
  }

  /// Delete Category
  Future<bool> deleteCategory(int id) async {
    try {
      await _repository.deleteCategory(id);

      _categories.removeWhere((c) => c.id == id);

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("Delete Category Error: $e");
      return false;
    }
  }

  /// Refresh Categories
  Future<void> refresh() async {
    await fetchCategories();
  }
}