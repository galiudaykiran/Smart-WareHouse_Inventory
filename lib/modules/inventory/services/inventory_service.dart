import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/shared_pref_service.dart';
import '../../product/models/product.dart';
import '../models/inventory_history.dart';
import '../models/inventory_item.dart';

class InventoryService {
  final Dio _dio = ApiClient().dio;

  /// Get All Inventory (with Product Fallback)
  Future<List<InventoryItem>> getInventory({
    int page = 0,
    int size = 10,
  }) async {
    final token = await SharedPrefService.getToken();

    try {
      final response = await _dio.get(
        ApiConstants.inventory,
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

      final dynamic data = response.data;
      List<dynamic> list;

      if (data is Map<String, dynamic> && data.containsKey("content")) {
        list = data["content"];
      } else if (data is List) {
        list = data;
      } else {
        list = [];
      }

      if (list.isNotEmpty) {
        return list.map((e) => InventoryItem.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Primary inventory endpoint error/empty: $e");
    }

    // Fallback to Products endpoint if /api/inventory is empty or 404
    try {
      final response = await _dio.get(
        ApiConstants.products,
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

      final dynamic data = response.data;
      List<dynamic> prodList;

      if (data is Map<String, dynamic> && data.containsKey("content")) {
        prodList = data["content"];
      } else if (data is List) {
        prodList = data;
      } else {
        prodList = [];
      }

      return prodList.map((e) {
        final prod = Product.fromJson(e);
        return InventoryItem(
          id: prod.id,
          productId: prod.id,
          productName: prod.productName,
          productSku: prod.sku,
          quantity: prod.quantity,
          availableQuantity: prod.quantity,
          minStockLevel: prod.minStockLevel,
          unit: prod.unit,
          product: prod,
        );
      }).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Get Inventory by Warehouse
  Future<List<InventoryItem>> getInventoryByWarehouse(int warehouseId) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        "${ApiConstants.inventory}/warehouse/$warehouseId",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list = (data is List) ? data : (data["content"] ?? []);
      return list.map((e) => InventoryItem.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message);
    }
  }

  /// Get Low Stock Inventory
  Future<List<InventoryItem>> getLowStockInventory() async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.inventoryLowStock,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list = (data is List) ? data : (data["content"] ?? []);
      return list.map((e) => InventoryItem.fromJson(e)).toList();
    } on DioException catch (e) {
      debugPrint("Get Low Stock Inventory error: $e");
      final all = await getInventory();
      return all.where((i) => i.quantity <= i.minStockLevel).toList();
    }
  }

  /// Get Out Of Stock Inventory
  Future<List<InventoryItem>> getOutOfStockInventory() async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        ApiConstants.inventoryOutOfStock,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list = (data is List) ? data : (data["content"] ?? []);
      return list.map((e) => InventoryItem.fromJson(e)).toList();
    } on DioException catch (e) {
      debugPrint("Get Out Of Stock Inventory error: $e");
      final all = await getInventory();
      return all.where((i) => i.quantity <= 0).toList();
    }
  }

  /// Get Inventory History for Product
  Future<List<InventoryHistory>> getInventoryHistory(int productId) async {
    try {
      final token = await SharedPrefService.getToken();

      final response = await _dio.get(
        "${ApiConstants.inventoryHistory}/$productId",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
          },
        ),
      );

      final dynamic data = response.data;
      List<dynamic> list = (data is List) ? data : (data["content"] ?? []);
      return list.map((e) => InventoryHistory.fromJson(e)).toList();
    } on DioException catch (e) {
      debugPrint("Get History Error: $e");
      return [];
    }
  }

  /// Add Stock
  Future<bool> addStock({
    required int productId,
    required int warehouseId,
    required int quantity,
    String? remarks,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        ApiConstants.inventoryAddStock,
        data: {
          "productId": productId,
          "product_id": productId,
          "warehouseId": warehouseId,
          "warehouse_id": warehouseId,
          "quantity": quantity,
          if (remarks != null && remarks.isNotEmpty) "remarks": remarks,
          if (remarks != null && remarks.isNotEmpty) "reason": remarks,
        },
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

  /// Remove Stock
  Future<bool> removeStock({
    required int productId,
    required int warehouseId,
    required int quantity,
    String? reason,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        ApiConstants.inventoryRemoveStock,
        data: {
          "productId": productId,
          "product_id": productId,
          "warehouseId": warehouseId,
          "warehouse_id": warehouseId,
          "quantity": quantity,
          if (reason != null && reason.isNotEmpty) "reason": reason,
        },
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

  /// Transfer Stock
  Future<bool> transferStock({
    required int productId,
    required int fromWarehouseId,
    required int toWarehouseId,
    required int quantity,
    String? remarks,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        ApiConstants.inventoryTransfer,
        data: {
          "productId": productId,
          "product_id": productId,
          "fromWarehouseId": fromWarehouseId,
          "toWarehouseId": toWarehouseId,
          "warehouseFrom": fromWarehouseId,
          "warehouseTo": toWarehouseId,
          "quantity": quantity,
          if (remarks != null && remarks.isNotEmpty) "remarks": remarks,
        },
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

  /// Adjust Stock
  Future<bool> adjustStock({
    required int productId,
    required int warehouseId,
    required int actualQuantity,
    String? reason,
  }) async {
    try {
      final token = await SharedPrefService.getToken();

      await _dio.post(
        ApiConstants.inventoryAdjustment,
        data: {
          "productId": productId,
          "product_id": productId,
          "warehouseId": warehouseId,
          "warehouse_id": warehouseId,
          "actualQuantity": actualQuantity,
          "quantity": actualQuantity,
          if (reason != null && reason.isNotEmpty) "reason": reason,
        },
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
