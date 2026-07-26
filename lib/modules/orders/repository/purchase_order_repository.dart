import '../models/purchase_order.dart';
import '../services/purchase_order_service.dart';

class PurchaseOrderRepository {
  final PurchaseOrderService _service = PurchaseOrderService();

  Future<List<PurchaseOrder>> getPurchaseOrders({int page = 0, int size = 10}) {
    return _service.getPurchaseOrders(page: page, size: size);
  }

  Future<PurchaseOrder> getPurchaseOrderById(int id) {
    return _service.getPurchaseOrderById(id);
  }

  Future<PurchaseOrder> createPurchaseOrder(PurchaseOrder order) {
    return _service.createPurchaseOrder(order);
  }

  Future<PurchaseOrder> updatePurchaseOrder(PurchaseOrder order) {
    return _service.updatePurchaseOrder(order);
  }

  Future<bool> approvePurchaseOrder(int id) {
    return _service.approvePurchaseOrder(id);
  }

  Future<bool> rejectPurchaseOrder(int id, {String? reason}) {
    return _service.rejectPurchaseOrder(id, reason: reason);
  }
}
