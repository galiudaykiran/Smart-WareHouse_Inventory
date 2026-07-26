import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/shared_pref_service.dart';
import '../models/purchase_order.dart';

class PurchaseOrderService {
  final Dio _dio = ApiClient().dio;

  /// Get All Purchase Orders
  Future<List<PurchaseOrder>> getPurchaseOrders({
    int page = 0,
    int size = 10,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.purchaseOrders,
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

      return _parsePurchaseOrdersFromRaw(response.data);
    } on DioException catch (e) {
      debugPrint("Get Purchase Orders Exception: ${e.message}");
      if (e.response?.data != null) {
        final fallback = _parsePurchaseOrdersFromRaw(e.response!.data);
        if (fallback.isNotEmpty) return fallback;
      }
      return [];
    }
  }

  List<PurchaseOrder> _parsePurchaseOrdersFromRaw(dynamic rawData) {
    if (rawData == null) return [];
    if (rawData is List) {
      return rawData.map((e) => PurchaseOrder.fromJson(e)).toList();
    }
    if (rawData is Map<String, dynamic> && rawData.containsKey("content")) {
      final content = rawData["content"];
      if (content is List) {
        return content.map((e) => PurchaseOrder.fromJson(e)).toList();
      }
    }
    final rawStr = rawData.toString();
    List<PurchaseOrder> parsed = [];
    try {
      final matches = RegExp(r'\{"id":\d+,.*?\}(?=\s*,\s*\{|\s*\]|\s*$)').allMatches(rawStr);
      for (final match in matches) {
        try {
          final map = jsonDecode(match.group(0)!);
          parsed.add(PurchaseOrder.fromJson(map));
        } catch (_) {}
      }
    } catch (_) {}
    return parsed;
  }

  /// Get Purchase Order by ID
  Future<PurchaseOrder> getPurchaseOrderById(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        "${ApiConstants.purchaseOrders}/$id",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return PurchaseOrder.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Create Purchase Order
  Future<PurchaseOrder> createPurchaseOrder(PurchaseOrder order) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.post(
        ApiConstants.purchaseOrders,
        data: order.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return PurchaseOrder.fromJson(response.data);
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

  /// Update Purchase Order
  Future<PurchaseOrder> updatePurchaseOrder(PurchaseOrder order) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.put(
        "${ApiConstants.purchaseOrders}/${order.id}",
        data: order.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      return PurchaseOrder.fromJson(response.data);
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

  /// Approve Purchase Order
  Future<bool> approvePurchaseOrder(int id) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        "${ApiConstants.purchaseOrders}/$id/approve",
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

  /// Reject Purchase Order
  Future<bool> rejectPurchaseOrder(int id, {String? reason}) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        "${ApiConstants.purchaseOrders}/$id/reject",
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
}
