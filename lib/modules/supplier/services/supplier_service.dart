import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/shared_pref_service.dart';
import '../models/supplier.dart';

class SupplierService {
  final Dio _dio = ApiClient().dio;

  /// Get All Suppliers
  Future<List<Supplier>> getSuppliers({
    int page = 0,
    int size = 10,
    String? sortBy,
    String? sortDir,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.suppliers,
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

      return list.map((e) => Supplier.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Get Supplier by ID
  Future<Supplier> getSupplierById(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        "${ApiConstants.suppliers}/$id",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Supplier.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Add Supplier
  Future<Supplier> addSupplier(Supplier supplier) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.post(
        ApiConstants.suppliers,
        data: supplier.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Supplier.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Update Supplier
  Future<Supplier> updateSupplier(Supplier supplier) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.put(
        "${ApiConstants.suppliers}/${supplier.id}",
        data: supplier.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return Supplier.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Delete Supplier
  Future<void> deleteSupplier(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.delete(
        "${ApiConstants.suppliers}/$id",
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
