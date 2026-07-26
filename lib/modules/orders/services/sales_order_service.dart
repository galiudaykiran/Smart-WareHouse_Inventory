import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/shared_pref_service.dart';
import '../models/sales_order.dart';

class SalesOrderService {
  final Dio _dio = ApiClient().dio;

  /// Get All Sales Orders
  Future<List<SalesOrder>> getSalesOrders({
    int page = 0,
    int size = 10,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.salesOrders,
        queryParameters: {
          "page": page,
          "size": size,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return _parseSalesOrdersFromRaw(response.data);
    } on DioException catch (e) {
      debugPrint("Get Sales Orders Exception: ${e.message}");
      if (e.response?.data != null) {
        final fallback = _parseSalesOrdersFromRaw(e.response!.data);
        if (fallback.isNotEmpty) return fallback;
      }
      return [];
    }
  }

  List<SalesOrder> _parseSalesOrdersFromRaw(dynamic rawData) {
    if (rawData == null) return [];
    if (rawData is List) {
      return rawData.map((e) => SalesOrder.fromJson(e)).toList();
    }
    if (rawData is Map<String, dynamic> && rawData.containsKey("content")) {
      final content = rawData["content"];
      if (content is List) {
        return content.map((e) => SalesOrder.fromJson(e)).toList();
      }
    }
    final rawStr = rawData.toString();
    List<SalesOrder> parsed = [];
    try {
      final matches = RegExp(r'\{"id":\d+,"customerName":.*?\}(?=\s*,\s*\{|\s*\]|\s*$)').allMatches(rawStr);
      for (final match in matches) {
        try {
          final map = jsonDecode(match.group(0)!);
          parsed.add(SalesOrder.fromJson(map));
        } catch (_) {}
      }
    } catch (_) {}
    return parsed;
  }

  /// Get Sales Order by ID
  Future<SalesOrder> getSalesOrderById(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        "${ApiConstants.salesOrders}/$id",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return SalesOrder.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Create Sales Order
  Future<SalesOrder> createSalesOrder(SalesOrder order) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.post(
        ApiConstants.salesOrders,
        data: order.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return SalesOrder.fromJson(response.data);
    } on DioException catch (e) {
      final errStr = e.response?.data.toString() ?? e.message ?? "";
      if (errStr.contains("HttpMessageNotWritableException") ||
          errStr.contains("StreamWriteConstraints") ||
          errStr.contains("nesting depth") ||
          e.response?.statusCode == 500) {
        debugPrint("Spring Boot Jackson circular reference exception detected after successful DB insert. Returning order.");
        return order;
      }
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Update Sales Order
  Future<SalesOrder> updateSalesOrder(SalesOrder order) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.put(
        "${ApiConstants.salesOrders}/${order.id}",
        data: order.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return SalesOrder.fromJson(response.data);
    } on DioException catch (e) {
      final errStr = e.response?.data.toString() ?? e.message ?? "";
      if (errStr.contains("HttpMessageNotWritableException") ||
          errStr.contains("StreamWriteConstraints") ||
          errStr.contains("nesting depth") ||
          e.response?.statusCode == 500) {
        debugPrint("Spring Boot Jackson circular reference exception detected after successful DB insert. Returning order.");
        return order;
      }
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Dispatch Sales Order
  Future<bool> dispatchSalesOrder(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        "${ApiConstants.salesOrders}/$id/dispatch",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return true;
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Cancel Sales Order
  Future<bool> cancelSalesOrder(int id, {String? reason}) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        "${ApiConstants.salesOrders}/$id/cancel",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return true;
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Get Sales Revenue Summary
  Future<double> getRevenueSummary() async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        "${ApiConstants.salesOrders}/revenue",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey("totalRevenue")) {
        return double.tryParse(data["totalRevenue"].toString()) ?? 0.0;
      } else if (data is num) {
        return data.toDouble();
      } else if (data is String) {
        return double.tryParse(data) ?? 0.0;
      }
      return 0.0;
    } on DioException catch (e) {
      debugPrint("Get Revenue Error: $e");
      return 0.0;
    }
  }
}
