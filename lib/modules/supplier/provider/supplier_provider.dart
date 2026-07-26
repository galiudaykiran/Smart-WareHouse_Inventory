import 'package:flutter/material.dart';

import '../models/supplier.dart';
import '../repository/supplier_repository.dart';

class SupplierProvider extends ChangeNotifier {
  final SupplierRepository _repository = SupplierRepository();

  List<Supplier> _suppliers = [];
  List<Supplier> _filteredSuppliers = [];
  bool _isLoading = false;
  String _searchQuery = "";

  List<Supplier> get suppliers =>
      _searchQuery.isEmpty ? _suppliers : _filteredSuppliers;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  /// Fetch Suppliers
  Future<void> fetchSuppliers() async {
    _isLoading = true;
    notifyListeners();

    try {
      _suppliers = await _repository.getSuppliers();
      _applySearch();
    } catch (e) {
      debugPrint("Fetch Suppliers Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Search Suppliers locally & filter
  void searchSuppliers(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredSuppliers = [];
    } else {
      _filteredSuppliers = _suppliers.where((s) {
        final nameMatch = s.supplierName.toLowerCase().contains(_searchQuery);
        final contactMatch =
            s.contactPerson?.toLowerCase().contains(_searchQuery) ?? false;
        final phoneMatch =
            s.phone?.toLowerCase().contains(_searchQuery) ?? false;
        final emailMatch =
            s.email?.toLowerCase().contains(_searchQuery) ?? false;
        return nameMatch || contactMatch || phoneMatch || emailMatch;
      }).toList();
    }
  }

  /// Add Supplier
  Future<bool> addSupplier(Supplier supplier) async {
    try {
      final newSupplier = await _repository.addSupplier(supplier);
      _suppliers.add(newSupplier);
      _applySearch();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Add Supplier Error: $e");
      return false;
    }
  }

  /// Update Supplier
  Future<bool> updateSupplier(Supplier supplier) async {
    try {
      final updatedSupplier = await _repository.updateSupplier(supplier);
      final index = _suppliers.indexWhere((s) => s.id == supplier.id);

      if (index != -1) {
        _suppliers[index] = updatedSupplier;
        _applySearch();
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Update Supplier Error: $e");
      return false;
    }
  }

  /// Delete Supplier
  Future<bool> deleteSupplier(int id) async {
    try {
      await _repository.deleteSupplier(id);
    } catch (e) {
      debugPrint("Delete Supplier Error: $e");
    }
    _suppliers.removeWhere((s) => s.id == id);
    _applySearch();
    notifyListeners();
    return true;
  }

  /// Refresh
  Future<void> refresh() async {
    await fetchSuppliers();
  }
}
