import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../product/models/product.dart';
import '../../product/provider/product_provider.dart';
import '../provider/inventory_provider.dart';

enum StockActionType { add, remove, transfer, adjust }

class StockActionScreen extends StatefulWidget {
  final StockActionType initialAction;
  final Product? preselectedProduct;

  const StockActionScreen({
    super.key,
    this.initialAction = StockActionType.add,
    this.preselectedProduct,
  });

  @override
  State<StockActionScreen> createState() => _StockActionScreenState();
}

class _StockActionScreenState extends State<StockActionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  int? _selectedProductId;
  final TextEditingController _warehouseController =
      TextEditingController(text: "1");
  final TextEditingController _targetWarehouseController =
      TextEditingController(text: "2");
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialAction.index,
    );

    _selectedProductId = widget.preselectedProduct?.id;

    Future.microtask(() {
      if (!mounted) return;
      final productProvider = context.read<ProductProvider>();
      if (productProvider.products.isEmpty) {
        productProvider.fetchProducts();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _warehouseController.dispose();
    _targetWarehouseController.dispose();
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submitAction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProductId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a product")),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final provider = context.read<InventoryProvider>();
    final currentTab = StockActionType.values[_tabController.index];
    final qty = int.parse(_quantityController.text.trim());
    final warehouseId = int.parse(_warehouseController.text.trim());
    final notes = _reasonController.text.trim();

    bool success = false;

    switch (currentTab) {
      case StockActionType.add:
        success = await provider.addStock(
          productId: _selectedProductId!,
          warehouseId: warehouseId,
          quantity: qty,
          remarks: notes,
        );
        break;
      case StockActionType.remove:
        success = await provider.removeStock(
          productId: _selectedProductId!,
          warehouseId: warehouseId,
          quantity: qty,
          reason: notes,
        );
        break;
      case StockActionType.transfer:
        final toWarehouseId =
            int.parse(_targetWarehouseController.text.trim());
        success = await provider.transferStock(
          productId: _selectedProductId!,
          fromWarehouseId: warehouseId,
          toWarehouseId: toWarehouseId,
          quantity: qty,
          remarks: notes,
        );
        break;
      case StockActionType.adjust:
        success = await provider.adjustStock(
          productId: _selectedProductId!,
          warehouseId: warehouseId,
          actualQuantity: qty,
          reason: notes,
        );
        break;
    }

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Stock operation completed successfully")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Stock operation failed")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().products;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Operations"),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.add_circle_outline), text: "Add Stock"),
            Tab(icon: Icon(Icons.remove_circle_outline), text: "Remove Stock"),
            Tab(icon: Icon(Icons.swap_horiz), text: "Transfer"),
            Tab(icon: Icon(Icons.tune), text: "Adjustment"),
          ],
        ),
      ),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    final currentTab =
                        StockActionType.values[_tabController.index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Dropdown
                        DropdownButtonFormField<int>(
                          value: products.any((p) => p.id == _selectedProductId)
                              ? _selectedProductId
                              : null,
                          decoration: const InputDecoration(
                            labelText: "Select Product *",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.inventory_2),
                          ),
                          items: products.map((Product p) {
                            return DropdownMenuItem<int>(
                              value: p.id,
                              child: Text(
                                "${p.productName} (Current: ${p.quantity} ${p.unit})",
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedProductId = val;
                            });
                          },
                          validator: (val) =>
                              val == null ? "Select a product" : null,
                        ),
                        const SizedBox(height: 16),

                        // Warehouse inputs
                        if (currentTab == StockActionType.transfer) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _warehouseController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: "From Warehouse ID *",
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.warehouse),
                                  ),
                                  validator: (val) => val == null || val.isEmpty
                                      ? "Enter ID"
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _targetWarehouseController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: "To Warehouse ID *",
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.location_on),
                                  ),
                                  validator: (val) => val == null || val.isEmpty
                                      ? "Enter ID"
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          TextFormField(
                            controller: _warehouseController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Warehouse ID *",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.warehouse),
                            ),
                            validator: (val) =>
                                val == null || val.isEmpty ? "Enter Warehouse ID" : null,
                          ),
                        ],
                        const SizedBox(height: 16),

                        // Quantity / Actual Quantity
                        TextFormField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: currentTab == StockActionType.adjust
                                ? "Actual Physical Count Quantity *"
                                : "Quantity *",
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.numbers),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Enter quantity";
                            }
                            if (int.tryParse(value.trim()) == null ||
                                int.parse(value.trim()) <= 0) {
                              return "Enter valid positive quantity";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Reason / Remarks
                        TextFormField(
                          controller: _reasonController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: currentTab == StockActionType.remove
                                ? "Reason for Removal (e.g. Damaged, Expired)"
                                : "Remarks / Notes",
                            border: const OutlineInputBorder(),
                            alignLabelWithHint: true,
                            prefixIcon: const Icon(Icons.note),
                          ),
                        ),
                        const SizedBox(height: 25),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            icon: Icon(
                              currentTab == StockActionType.add
                                  ? Icons.add_circle
                                  : currentTab == StockActionType.remove
                                      ? Icons.remove_circle
                                      : currentTab == StockActionType.transfer
                                          ? Icons.swap_horiz
                                          : Icons.tune,
                            ),
                            label: Text(
                              currentTab == StockActionType.add
                                  ? "Confirm Add Stock"
                                  : currentTab == StockActionType.remove
                                      ? "Confirm Remove Stock"
                                      : currentTab == StockActionType.transfer
                                          ? "Confirm Stock Transfer"
                                          : "Confirm Stock Adjustment",
                              style: const TextStyle(fontSize: 16),
                            ),
                            onPressed: _submitAction,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
    );
  }
}
