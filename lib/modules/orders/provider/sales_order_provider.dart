import 'package:flutter/material.dart';

import '../models/sales_order.dart';
import '../repository/sales_order_repository.dart';

class SalesOrderProvider extends ChangeNotifier {
  final SalesOrderRepository _repository = SalesOrderRepository();

  List<SalesOrder> _orders = [];
  double _totalRevenue = 0.0;
  bool _isLoading = false;
  String _selectedStatus = "ALL";
  String _searchQuery = "";

  List<SalesOrder> get orders {
    List<SalesOrder> list = _orders;

    if (_selectedStatus != "ALL") {
      list = list.where((o) => o.status.toUpperCase() == _selectedStatus).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((o) {
        final orderNoMatch = o.orderNumber?.toLowerCase().contains(_searchQuery) ?? false;
        final customerMatch = o.customerName?.toLowerCase().contains(_searchQuery) ?? false;
        return orderNoMatch || customerMatch;
      }).toList();
    }

    return list;
  }

  double get totalRevenue => _totalRevenue;
  bool get isLoading => _isLoading;
  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;

  /// Fetch Sales Orders
  Future<void> fetchSalesOrders({bool isRefresh = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final fetched = await _repository.getSalesOrders();
      if (fetched.isNotEmpty || _orders.isEmpty) {
        _orders = fetched;
      }
      await fetchRevenue();
    } catch (e) {
      debugPrint("Fetch Sales Orders Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Fetch Total Revenue
  Future<void> fetchRevenue() async {
    try {
      _totalRevenue = await _repository.getRevenueSummary();
      if (_totalRevenue == 0.0 && _orders.isNotEmpty) {
        _totalRevenue = _orders.fold(0.0, (sum, o) => sum + o.totalAmount);
      }
    } catch (e) {
      debugPrint("Fetch Revenue Error: $e");
    }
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

  /// Create Sales Order
  Future<bool> createSalesOrder(SalesOrder order) async {
    try {
      final newOrder = await _repository.createSalesOrder(order);
      _orders.insert(0, newOrder);
      await fetchRevenue();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Create Sales Order Error: $e");
      return false;
    }
  }

  /// Update Sales Order
  Future<bool> updateSalesOrder(SalesOrder order) async {
    try {
      final updatedOrder = await _repository.updateSalesOrder(order);
      final index = _orders.indexWhere((o) => o.id == order.id);
      if (index != -1) {
        _orders[index] = updatedOrder;
      }
      await fetchRevenue();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Update Sales Order Error: $e");
      return false;
    }
  }

  /// Dispatch Order
  Future<bool> dispatchSalesOrder(int id) async {
    try {
      bool success = await _repository.dispatchSalesOrder(id);
      if (success) {
        final index = _orders.indexWhere((o) => o.id == id);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: "DISPATCHED");
        }
        await fetchRevenue();
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint("Dispatch Order Error: $e");
      return false;
    }
  }

  /// Cancel Order
  Future<bool> cancelSalesOrder(int id, {String? reason}) async {
    try {
      bool success = await _repository.cancelSalesOrder(id, reason: reason);
      if (success) {
        final index = _orders.indexWhere((o) => o.id == id);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: "CANCELLED");
        }
        await fetchRevenue();
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint("Cancel Order Error: $e");
      return false;
    }
  }

  /// Refresh
  Future<void> refresh() async {
    await fetchSalesOrders(isRefresh: true);
  }
}
