import '../models/sales_order.dart';
import '../services/sales_order_service.dart';

class SalesOrderRepository {
  final SalesOrderService _service = SalesOrderService();

  Future<List<SalesOrder>> getSalesOrders({int page = 0, int size = 10}) {
    return _service.getSalesOrders(page: page, size: size);
  }

  Future<SalesOrder> getSalesOrderById(int id) {
    return _service.getSalesOrderById(id);
  }

  Future<SalesOrder> createSalesOrder(SalesOrder order) {
    return _service.createSalesOrder(order);
  }

  Future<SalesOrder> updateSalesOrder(SalesOrder order) {
    return _service.updateSalesOrder(order);
  }

  Future<bool> dispatchSalesOrder(int id) {
    return _service.dispatchSalesOrder(id);
  }

  Future<bool> cancelSalesOrder(int id, {String? reason}) {
    return _service.cancelSalesOrder(id, reason: reason);
  }

  Future<double> getRevenueSummary() {
    return _service.getRevenueSummary();
  }
}
