import 'dart:io';
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/shared_pref_service.dart';
import '../models/product.dart';

class ProductService {
  final Dio _dio = ApiClient().dio;

  /// Get All Products (Paginated)
  Future<List<Product>> getProducts({
    int page = 0,
    int size = 10,
    String? sortBy,
    String? sortDir,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.products,
        queryParameters: {
          "page": page,
          "size": size,
          if (sortBy != null && sortBy.isNotEmpty) "sortBy": sortBy,
          if (sortDir != null && sortDir.isNotEmpty) "sortDir": sortDir,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list;

      if (data is Map<String, dynamic> && data.containsKey("content")) {
        list = data["content"];
      } else if (data is List) {
        list = data;
      } else {
        list = [];
      }

      return list.map((e) => Product.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Get Product by ID
  Future<Product> getProductById(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        "${ApiConstants.products}/$id",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Product.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Add Product
  Future<Product> addProduct(Product product) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.post(
        ApiConstants.products,
        data: product.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Product.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Update Product
  Future<Product> updateProduct(Product product) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.put(
        "${ApiConstants.products}/${product.id}",
        data: product.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Product.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Delete Product
  Future<void> deleteProduct(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.delete(
        "${ApiConstants.products}/$id",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Search Products
  Future<List<Product>> searchProducts(
    String query, {
    int page = 0,
    int size = 10,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.productsSearch,
        queryParameters: {
          "query": query,
          "name": query,
          "keyword": query,
          "page": page,
          "size": size,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list;

      if (data is Map<String, dynamic> && data.containsKey("content")) {
        list = data["content"];
      } else if (data is List) {
        list = data;
      } else {
        list = [];
      }

      return list.map((e) => Product.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Filter Products
  Future<List<Product>> filterProducts({
    int? categoryId,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.productsFilter,
        queryParameters: {
          if (categoryId != null) "categoryId": categoryId,
          "page": page,
          "size": size,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list;

      if (data is Map<String, dynamic> && data.containsKey("content")) {
        list = data["content"];
      } else if (data is List) {
        list = data;
      } else {
        list = [];
      }

      return list.map((e) => Product.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Get Low Stock Products
  Future<List<Product>> getLowStockProducts() async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.productsLowStock,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list;

      if (data is Map<String, dynamic> && data.containsKey("content")) {
        list = data["content"];
      } else if (data is List) {
        list = data;
      } else {
        list = [];
      }

      return list.map((e) => Product.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Upload Product Image
  Future<String?> uploadImage(int id, File imageFile) async {
    try {
      final token = await SharedPrefService.getToken();

      String fileName = imageFile.path.split('/').last;

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        "${ApiConstants.products}/$id/upload-image",
        data: formData,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      if (response.data is Map<String, dynamic> &&
          response.data.containsKey("imageUrl")) {
        return response.data["imageUrl"];
      } else if (response.data is String) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }
}
