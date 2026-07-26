import 'package:flutter/material.dart';

import '../models/inventory_history.dart';
import '../models/inventory_item.dart';
import '../repository/inventory_repository.dart';

enum InventoryFilterMode { all, lowStock, outOfStock }

class InventoryProvider extends ChangeNotifier {
  final InventoryRepository _repository = InventoryRepository();

  List<InventoryItem> _allInventoryItems = [];
  List<InventoryHistory> _historyList = [];

  bool _isLoading = false;
  bool _isLoadingHistory = false;
  InventoryFilterMode _filterMode = InventoryFilterMode.all;
  String _searchQuery = "";

  List<InventoryItem> get inventoryItems {
    List<InventoryItem> list = _allInventoryItems;

    if (_filterMode == InventoryFilterMode.lowStock) {
      list = list.where((item) {
        return item.quantity <= item.minStockLevel || item.isLowStock || item.quantity <= 15;
      }).toList();
    } else if (_filterMode == InventoryFilterMode.outOfStock) {
      list = list.where((item) {
        return item.quantity <= 0 || item.isOutOfStock;
      }).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((item) {
        final nameMatch = item.productName.toLowerCase().contains(_searchQuery);
        final skuMatch = item.productSku?.toLowerCase().contains(_searchQuery) ?? false;
        final warehouseMatch = item.warehouseName?.toLowerCase().contains(_searchQuery) ?? false;
        return nameMatch || skuMatch || warehouseMatch;
      }).toList();
    }

    return list;
  }

  List<InventoryHistory> get historyList => _historyList;
  bool get isLoading => _isLoading;
  bool get isLoadingHistory => _isLoadingHistory;
  InventoryFilterMode get filterMode => _filterMode;
  String get searchQuery => _searchQuery;

  /// Fetch Inventory List
  Future<void> fetchInventory({bool isRefresh = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _allInventoryItems = await _repository.getInventory();
    } catch (e) {
      debugPrint("Fetch Inventory Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Change Filter Mode
  void setFilterMode(InventoryFilterMode mode) {
    _filterMode = mode;
    notifyListeners();
  }

  /// Search Local Inventory
  void searchInventory(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  /// Fetch Product History
  Future<void> fetchHistory(int productId) async {
    _isLoadingHistory = true;
    _historyList = [];
    notifyListeners();

    try {
      _historyList = await _repository.getInventoryHistory(productId);
    } catch (e) {
      debugPrint("Fetch History Error: $e");
    }

    _isLoadingHistory = false;
    notifyListeners();
  }

  /// Add Stock
  Future<bool> addStock({
    required int productId,
    required int warehouseId,
    required int quantity,
    String? remarks,
  }) async {
    try {
      bool success = await _repository.addStock(
        productId: productId,
        warehouseId: warehouseId,
        quantity: quantity,
        remarks: remarks,
      );
      if (success) await fetchInventory();
      return success;
    } catch (e) {
      debugPrint("Add Stock Error: $e");
      return false;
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
      bool success = await _repository.removeStock(
        productId: productId,
        warehouseId: warehouseId,
        quantity: quantity,
        reason: reason,
      );
      if (success) await fetchInventory();
      return success;
    } catch (e) {
      debugPrint("Remove Stock Error: $e");
      return false;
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
      bool success = await _repository.transferStock(
        productId: productId,
        fromWarehouseId: fromWarehouseId,
        toWarehouseId: toWarehouseId,
        quantity: quantity,
        remarks: remarks,
      );
      if (success) await fetchInventory();
      return success;
    } catch (e) {
      debugPrint("Transfer Stock Error: $e");
      return false;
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
      bool success = await _repository.adjustStock(
        productId: productId,
        warehouseId: warehouseId,
        actualQuantity: actualQuantity,
        reason: reason,
      );
      if (success) await fetchInventory();
      return success;
    } catch (e) {
      debugPrint("Adjust Stock Error: $e");
      return false;
    }
  }

  /// Refresh
  Future<void> refresh() async {
    await fetchInventory();
  }
}
