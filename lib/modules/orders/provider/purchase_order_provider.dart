import 'package:flutter/material.dart';

import '../models/purchase_order.dart';
import '../repository/purchase_order_repository.dart';

class PurchaseOrderProvider extends ChangeNotifier {
  final PurchaseOrderRepository _repository = PurchaseOrderRepository();

  List<PurchaseOrder> _orders = [];
  bool _isLoading = false;
  String _selectedStatus = "ALL";
  String _searchQuery = "";

  List<PurchaseOrder> get orders {
    List<PurchaseOrder> list = _orders;

    if (_selectedStatus != "ALL") {
      list = list.where((o) => o.status.toUpperCase() == _selectedStatus).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((o) {
        final orderNoMatch = o.orderNumber?.toLowerCase().contains(_searchQuery) ?? false;
        final supplierMatch = o.supplierName?.toLowerCase().contains(_searchQuery) ?? false;
        return orderNoMatch || supplierMatch;
      }).toList();
    }

    return list;
  }

  bool get isLoading => _isLoading;
  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;

  /// Fetch Purchase Orders
  Future<void> fetchPurchaseOrders({bool isRefresh = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final fetched = await _repository.getPurchaseOrders();
      if (fetched.isNotEmpty || _orders.isEmpty) {
        _orders = fetched;
      }
    } catch (e) {
      debugPrint("Fetch Purchase Orders Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Filter by Status
  void setStatusFilter(String status) {
    _selectedStatus = status.toUpperCase();
    notifyListeners();
  }

  /// Search locally
  void searchOrders(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  /// Create Order
  Future<bool> createPurchaseOrder(PurchaseOrder order) async {
    try {
      final newOrder = await _repository.createPurchaseOrder(order);
      _orders.insert(0, newOrder);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Create Purchase Order Error: $e");
      return false;
    }
  }

  /// Update Order
  Future<bool> updatePurchaseOrder(PurchaseOrder order) async {
    try {
      final updatedOrder = await _repository.updatePurchaseOrder(order);
      final index = _orders.indexWhere((o) => o.id == order.id);
      if (index != -1) {
        _orders[index] = updatedOrder;
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Update Purchase Order Error: $e");
      return false;
    }
  }

  /// Approve Order
  Future<bool> approvePurchaseOrder(int id) async {
    try {
      bool success = await _repository.approvePurchaseOrder(id);
      if (success) {
        final index = _orders.indexWhere((o) => o.id == id);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: "APPROVED");
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint("Approve Order Error: $e");
      return false;
    }
  }

  /// Reject Order
  Future<bool> rejectPurchaseOrder(int id, {String? reason}) async {
    try {
      bool success = await _repository.rejectPurchaseOrder(id, reason: reason);
      if (success) {
        final index = _orders.indexWhere((o) => o.id == id);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: "REJECTED");
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint("Reject Order Error: $e");
      return false;
    }
  }

  /// Refresh
  Future<void> refresh() async {
    await fetchPurchaseOrders(isRefresh: true);
  }
}
