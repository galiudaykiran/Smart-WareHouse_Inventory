import 'dart:io';
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../repository/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  final ProductRepository _repository = ProductRepository();

  List<Product> _products = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  int _currentPage = 0;
  final int _pageSize = 10;
  bool _hasMore = true;

  String _searchQuery = "";
  int? _selectedCategoryId;
  bool _isLowStockOnly = false;
  String? _errorMessage;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;
  bool get isLowStockOnly => _isLowStockOnly;
  String? get errorMessage => _errorMessage;

  /// Initial / Refresh Fetch
  Future<void> fetchProducts({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 0;
      _hasMore = true;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      List<Product> fetchedList = [];

      if (_isLowStockOnly) {
        fetchedList = await _repository.getLowStockProducts();
        _hasMore = false;
      } else if (_searchQuery.isNotEmpty) {
        fetchedList = await _repository.searchProducts(
          _searchQuery,
          page: 0,
          size: _pageSize,
        );
        _hasMore = fetchedList.length >= _pageSize;
      } else if (_selectedCategoryId != null) {
        fetchedList = await _repository.filterProducts(
          categoryId: _selectedCategoryId,
          page: 0,
          size: _pageSize,
        );
        _hasMore = fetchedList.length >= _pageSize;
      } else {
        fetchedList = await _repository.getProducts(
          page: 0,
          size: _pageSize,
        );
        _hasMore = fetchedList.length >= _pageSize;
      }

      _products = fetchedList;
      _currentPage = 0;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint("Fetch Products Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load Next Page
  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore || _isLowStockOnly) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      List<Product> newItems = [];

      if (_searchQuery.isNotEmpty) {
        newItems = await _repository.searchProducts(
          _searchQuery,
          page: nextPage,
          size: _pageSize,
        );
      } else if (_selectedCategoryId != null) {
        newItems = await _repository.filterProducts(
          categoryId: _selectedCategoryId,
          page: nextPage,
          size: _pageSize,
        );
      } else {
        newItems = await _repository.getProducts(
          page: nextPage,
          size: _pageSize,
        );
      }

      if (newItems.isEmpty) {
        _hasMore = false;
      } else {
        _products.addAll(newItems);
        _currentPage = nextPage;
        if (newItems.length < _pageSize) {
          _hasMore = false;
        }
      }
    } catch (e) {
      debugPrint("Load More Error: $e");
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  /// Search
  Future<void> searchProducts(String query) async {
    _searchQuery = query.trim();
    await fetchProducts(isRefresh: true);
  }

  /// Filter by Category
  Future<void> filterByCategory(int? categoryId) async {
    _selectedCategoryId = categoryId;
    _isLowStockOnly = false;
    await fetchProducts(isRefresh: true);
  }

  /// Toggle Low Stock Filter
  Future<void> toggleLowStockFilter(bool value) async {
    _isLowStockOnly = value;
    if (value) {
      _selectedCategoryId = null;
      _searchQuery = "";
    }
    await fetchProducts(isRefresh: true);
  }

  /// Clear Filters
  Future<void> clearFilters() async {
    _searchQuery = "";
    _selectedCategoryId = null;
    _isLowStockOnly = false;
    await fetchProducts(isRefresh: true);
  }

  /// Add Product
  Future<bool> addProduct(Product product, {File? imageFile}) async {
    try {
      Product newProduct = await _repository.addProduct(product);

      if (imageFile != null && newProduct.id != null) {
        try {
          String? uploadedUrl = await _repository.uploadImage(newProduct.id!, imageFile);
          if (uploadedUrl != null) {
            newProduct = newProduct.copyWith(imageUrl: uploadedUrl);
          }
        } catch (imgErr) {
          debugPrint("Image upload failed: $imgErr");
        }
      }

      _products.insert(0, newProduct);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Add Product Error: $e");
      return false;
    }
  }

  /// Update Product
  Future<bool> updateProduct(Product product, {File? imageFile}) async {
    try {
      Product updatedProduct = await _repository.updateProduct(product);

      if (imageFile != null && updatedProduct.id != null) {
        try {
          String? uploadedUrl = await _repository.uploadImage(updatedProduct.id!, imageFile);
          if (uploadedUrl != null) {
            updatedProduct = updatedProduct.copyWith(imageUrl: uploadedUrl);
          }
        } catch (imgErr) {
          debugPrint("Image upload failed: $imgErr");
        }
      }

      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = updatedProduct;
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Update Product Error: $e");
      return false;
    }
  }

  /// Delete Product
  Future<bool> deleteProduct(int id) async {
    try {
      await _repository.deleteProduct(id);
    } catch (e) {
      debugPrint("Delete Product Error: $e");
    }
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
    return true;
  }

  /// Refresh
  Future<void> refresh() async {
    await fetchProducts(isRefresh: true);
  }
}
