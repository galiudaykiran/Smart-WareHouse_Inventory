import '../models/inventory_history.dart';
import '../models/inventory_item.dart';
import '../services/inventory_service.dart';

class InventoryRepository {
  final InventoryService _service = InventoryService();

  Future<List<InventoryItem>> getInventory({int page = 0, int size = 10}) {
    return _service.getInventory(page: page, size: size);
  }

  Future<List<InventoryItem>> getInventoryByWarehouse(int warehouseId) {
    return _service.getInventoryByWarehouse(warehouseId);
  }

  Future<List<InventoryItem>> getLowStockInventory() {
    return _service.getLowStockInventory();
  }

  Future<List<InventoryItem>> getOutOfStockInventory() {
    return _service.getOutOfStockInventory();
  }

  Future<List<InventoryHistory>> getInventoryHistory(int productId) {
    return _service.getInventoryHistory(productId);
  }

  Future<bool> addStock({
    required int productId,
    required int warehouseId,
    required int quantity,
    String? remarks,
  }) {
    return _service.addStock(
      productId: productId,
      warehouseId: warehouseId,
      quantity: quantity,
      remarks: remarks,
    );
  }

  Future<bool> removeStock({
    required int productId,
    required int warehouseId,
    required int quantity,
    String? reason,
  }) {
    return _service.removeStock(
      productId: productId,
      warehouseId: warehouseId,
      quantity: quantity,
      reason: reason,
    );
  }

  Future<bool> transferStock({
    required int productId,
    required int fromWarehouseId,
    required int toWarehouseId,
    required int quantity,
    String? remarks,
  }) {
    return _service.transferStock(
      productId: productId,
      fromWarehouseId: fromWarehouseId,
      toWarehouseId: toWarehouseId,
      quantity: quantity,
      remarks: remarks,
    );
  }

  Future<bool> adjustStock({
    required int productId,
    required int warehouseId,
    required int actualQuantity,
    String? reason,
  }) {
    return _service.adjustStock(
      productId: productId,
      warehouseId: warehouseId,
      actualQuantity: actualQuantity,
      reason: reason,
    );
  }
}
