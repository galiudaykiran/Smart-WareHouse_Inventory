import '../models/supplier.dart';
import '../services/supplier_service.dart';

class SupplierRepository {
  final SupplierService _service = SupplierService();

  /// Get All Suppliers
  Future<List<Supplier>> getSuppliers({
    int page = 0,
    int size = 10,
    String? sortBy,
    String? sortDir,
  }) {
    return _service.getSuppliers(
      page: page,
      size: size,
      sortBy: sortBy,
      sortDir: sortDir,
    );
  }

  /// Get Supplier by ID
  Future<Supplier> getSupplierById(int id) {
    return _service.getSupplierById(id);
  }

  /// Add Supplier
  Future<Supplier> addSupplier(Supplier supplier) {
    return _service.addSupplier(supplier);
  }

  /// Update Supplier
  Future<Supplier> updateSupplier(Supplier supplier) {
    return _service.updateSupplier(supplier);
  }

  /// Delete Supplier
  Future<void> deleteSupplier(int id) {
    return _service.deleteSupplier(id);
  }
}
