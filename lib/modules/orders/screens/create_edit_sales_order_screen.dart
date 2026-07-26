import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../product/models/product.dart';
import '../../product/provider/product_provider.dart';
import '../models/sales_order.dart';
import '../models/sales_order_item.dart';
import '../provider/sales_order_provider.dart';

class CreateEditSalesOrderScreen extends StatefulWidget {
  final SalesOrder? order;

  const CreateEditSalesOrderScreen({
    super.key,
    this.order,
  });

  @override
  State<CreateEditSalesOrderScreen> createState() =>
      _CreateEditSalesOrderScreenState();
}

class _CreateEditSalesOrderScreenState
    extends State<CreateEditSalesOrderScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _customerNameController;
  late TextEditingController _customerEmailController;
  late TextEditingController _shippingAddressController;
  late TextEditingController _notesController;

  final List<SalesOrderItem> _orderItems = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final so = widget.order;
    _customerNameController =
        TextEditingController(text: so?.customerName ?? '');
    _customerEmailController =
        TextEditingController(text: so?.customerEmail ?? '');
    _shippingAddressController =
        TextEditingController(text: so?.shippingAddress ?? '');
    _notesController = TextEditingController(text: so?.notes ?? '');

    if (so != null) {
      _orderItems.addAll(so.items);
    }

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
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _shippingAddressController.dispose();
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
                        SalesOrderItem(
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

    final provider = context.read<SalesOrderProvider>();

    final salesOrder = SalesOrder(
      id: widget.order?.id,
      customerName: _customerNameController.text.trim(),
      customerEmail: _customerEmailController.text.trim().isEmpty
          ? null
          : _customerEmailController.text.trim(),
      shippingAddress: _shippingAddressController.text.trim().isEmpty
          ? null
          : _shippingAddressController.text.trim(),
      status: widget.order?.status ?? "PENDING",
      totalAmount: _calculatedTotalAmount,
      items: _orderItems,
      notes: _notesController.text.trim(),
    );

    bool success;
    if (widget.order == null) {
      success = await provider.createSalesOrder(salesOrder);
    } else {
      success = await provider.updateSalesOrder(salesOrder);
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
                ? "Sales Order Created Successfully"
                : "Sales Order Updated Successfully",
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save Sales Order")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.order == null ? "New Sales Order" : "Edit Sales Order",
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
                    // Customer Name
                    TextFormField(
                      controller: _customerNameController,
                      decoration: const InputDecoration(
                        labelText: "Customer / Client Name *",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? "Enter customer name"
                          : null,
                    ),
                    const SizedBox(height: 15),

                    // Customer Email
                    TextFormField(
                      controller: _customerEmailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: "Customer Email",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Shipping Address
                    TextFormField(
                      controller: _shippingAddressController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: "Shipping Address",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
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
                        color: Colors.green.shade50,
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
                              color: Colors.green.shade900,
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
                        labelText: "Notes / Delivery Instructions",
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
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: Text(
                          widget.order == null
                              ? "Create Sales Order"
                              : "Update Sales Order",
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
