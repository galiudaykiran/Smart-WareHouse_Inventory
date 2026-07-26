import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/shared_pref_service.dart';

import '../models/category.dart';

class CategoryService {
  final Dio _dio = ApiClient().dio;

  /// Get All Categories
  Future<List<Category>> getCategories() async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.categories,
        queryParameters: {
          "page": 0,
          "size": 10,
          "sortBy": "categoryName",
          "sortDir": "asc",
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final List<dynamic> data = response.data["content"];

      return data.map((e) => Category.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Add Category
  Future<Category> addCategory(Category category) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.post(
        ApiConstants.categories,
        data: category.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Category.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Update Category
  Future<Category> updateCategory(Category category) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.put(
        "${ApiConstants.categories}/${category.id}",
        data: category.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Category.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Delete Category
  Future<void> deleteCategory(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.delete(
        "${ApiConstants.categories}/$id",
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
}