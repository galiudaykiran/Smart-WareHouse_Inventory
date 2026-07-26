import 'dart:io';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductRepository {
  final ProductService _service = ProductService();

  /// Get All Products (Paginated)
  Future<List<Product>> getProducts({
    int page = 0,
    int size = 10,
    String? sortBy,
    String? sortDir,
  }) {
    return _service.getProducts(
      page: page,
      size: size,
      sortBy: sortBy,
      sortDir: sortDir,
    );
  }

  /// Get Product by ID
  Future<Product> getProductById(int id) {
    return _service.getProductById(id);
  }

  /// Add Product
  Future<Product> addProduct(Product product) {
    return _service.addProduct(product);
  }

  /// Update Product
  Future<Product> updateProduct(Product product) {
    return _service.updateProduct(product);
  }

  /// Delete Product
  Future<void> deleteProduct(int id) {
    return _service.deleteProduct(id);
  }

  /// Search Products
  Future<List<Product>> searchProducts(
    String query, {
    int page = 0,
    int size = 10,
  }) {
    return _service.searchProducts(query, page: page, size: size);
  }

  /// Filter Products
  Future<List<Product>> filterProducts({
    int? categoryId,
    int page = 0,
    int size = 10,
  }) {
    return _service.filterProducts(categoryId: categoryId, page: page, size: size);
  }

  /// Get Low Stock Products
  Future<List<Product>> getLowStockProducts() {
    return _service.getLowStockProducts();
  }

  /// Upload Product Image
  Future<String?> uploadImage(int id, File imageFile) {
    return _service.uploadImage(id, imageFile);
  }
}
