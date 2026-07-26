import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../product/models/product.dart';
import '../../product/provider/product_provider.dart';
import '../../supplier/models/supplier.dart';
import '../../supplier/provider/supplier_provider.dart';
import '../models/purchase_order.dart';
import '../models/purchase_order_item.dart';
import '../provider/purchase_order_provider.dart';

class CreateEditPurchaseOrderScreen extends StatefulWidget {
  final PurchaseOrder? order;

  const CreateEditPurchaseOrderScreen({
    super.key,
    this.order,
  });

  @override
  State<CreateEditPurchaseOrderScreen> createState() =>
      _CreateEditPurchaseOrderScreenState();
}

class _CreateEditPurchaseOrderScreenState
    extends State<CreateEditPurchaseOrderScreen> {
  final _formKey = GlobalKey<FormState>();

  int? _selectedSupplierId;
  final TextEditingController _notesController = TextEditingController();
  final List<PurchaseOrderItem> _orderItems = [];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final po = widget.order;
    if (po != null) {
      _selectedSupplierId = po.supplierId;
      _notesController.text = po.notes ?? '';
      _orderItems.addAll(po.items);
    }

    Future.microtask(() {
      if (!mounted) return;
      final supplierProvider = context.read<SupplierProvider>();
      if (supplierProvider.suppliers.isEmpty) {
        supplierProvider.fetchSuppliers();
      }
      final productProvider = context.read<ProductProvider>();
      if (productProvider.products.isEmpty) {
        productProvider.fetchProducts();
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double get _calculatedTotalAmount =>
      _orderItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  void _showAddItemDialog() {
    final products = context.read<ProductProvider>().products;
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No products available to select.")),
      );
      return;
    }

    int? selectedProdId = products.first.id;
    final qtyController = TextEditingController(text: "1");
    final priceController = TextEditingController(
      text: products.first.price.toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              title: const Text("Add Product Item"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: selectedProdId,
                      decoration: const InputDecoration(
                        labelText: "Select Product",
                        border: OutlineInputBorder(),
                      ),
                      items: products.map((Product p) {
                        return DropdownMenuItem<int>(
                          value: p.id,
                          child: Text(
                            "${p.productName} (\$"
                            "${p.price.toStringAsFixed(2)})",
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedProdId = val;
                            final selectedProd =
                                products.firstWhere((p) => p.id == val);
                            priceController.text =
                                selectedProd.price.toString();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: qtyController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Quantity",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: "Unit Price (\$)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    final qty = int.tryParse(qtyController.text.trim()) ?? 1;
                    final price =
                        double.tryParse(priceController.text.trim()) ?? 0.0;
                    final prod =
                        products.firstWhere((p) => p.id == selectedProdId);

                    setState(() {
                      _orderItems.add(
                        PurchaseOrderItem(
                          productId: prod.id,
                          productName: prod.productName,
                          quantity: qty,
                          unitPrice: price,
                        ),
                      );
                    });

                    Navigator.pop(dialogCtx);
                  },
                  child: const Text("Add Item"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSupplierId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a supplier")),
      );
      return;
    }

    if (_orderItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please add at least one product item to the order"),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final provider = context.read<PurchaseOrderProvider>();

    final purchaseOrder = PurchaseOrder(
      id: widget.order?.id,
      supplierId: _selectedSupplierId,
      status: widget.order?.status ?? "PENDING",
      totalAmount: _calculatedTotalAmount,
      items: _orderItems,
      notes: _notesController.text.trim(),
    );

    bool success;
    if (widget.order == null) {
      success = await provider.createPurchaseOrder(purchaseOrder);
    } else {
      success = await provider.updatePurchaseOrder(purchaseOrder);
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.order == null
                ? "Purchase Order Created Successfully"
                : "Purchase Order Updated Successfully",
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save Purchase Order")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = context.watch<SupplierProvider>().suppliers;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.order == null
              ? "New Purchase Order"
              : "Edit Purchase Order",
        ),
        centerTitle: true,
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Supplier Select
                    DropdownButtonFormField<int>(
                      value: suppliers.any((s) => s.id == _selectedSupplierId)
                          ? _selectedSupplierId
                          : null,
                      decoration: const InputDecoration(
                        labelText: "Select Supplier *",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.local_shipping),
                      ),
                      items: suppliers.map((Supplier s) {
                        return DropdownMenuItem<int>(
                          value: s.id,
                          child: Text(s.supplierName),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedSupplierId = val;
                        });
                      },
                      validator: (val) =>
                          val == null ? "Please select a supplier" : null,
                    ),
                    const SizedBox(height: 20),

                    // Order Items Header & Add Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Order Items",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text("Add Item"),
                          onPressed: _showAddItemDialog,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Items List
                    if (_orderItems.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Center(
                          child: Text(
                            "No items added yet. Click 'Add Item' above.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _orderItems.length,
                        itemBuilder: (context, index) {
                          final item = _orderItems[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              title: Text(
                                item.productName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "${item.quantity} x \$${item.unitPrice.toStringAsFixed(2)}",
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "\$${item.totalPrice.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _orderItems.removeAt(index);
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                    const Divider(height: 30),

                    // Total Price Summary
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Amount:",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "\$${_calculatedTotalAmount.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Notes / Remarks
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Notes / Instructions",
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.send),
                        label: Text(
                          widget.order == null
                              ? "Submit Purchase Order"
                              : "Update Purchase Order",
                          style: const TextStyle(fontSize: 16),
                        ),
                        onPressed: _saveOrder,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
