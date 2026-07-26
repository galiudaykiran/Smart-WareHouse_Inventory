import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sales_order.dart';
import '../provider/sales_order_provider.dart';

class SalesOrderDetailScreen extends StatefulWidget {
  final SalesOrder order;

  const SalesOrderDetailScreen({
    super.key,
    required this.order,
  });

  @override
  State<SalesOrderDetailScreen> createState() =>
      _SalesOrderDetailScreenState();
}

class _SalesOrderDetailScreenState extends State<SalesOrderDetailScreen> {
  late SalesOrder _currentOrder;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case "DISPATCHED":
      case "DELIVERED":
        return Colors.green;
      case "CANCELLED":
      case "REJECTED":
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> _dispatchOrder() async {
    setState(() {
      _isProcessing = true;
    });

    final provider = context.read<SalesOrderProvider>();
    bool success = await provider.dispatchSalesOrder(_currentOrder.id!);

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      if (success) {
        _currentOrder = _currentOrder.copyWith(status: "DISPATCHED");
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? "Sales Order Dispatched Successfully"
              : "Failed to Dispatch Order",
        ),
      ),
    );
  }

  void _showCancelDialog() {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Cancel Sales Order"),
          content: TextField(
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: "Enter cancellation reason / remarks...",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Keep Order"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(ctx);

                setState(() {
                  _isProcessing = true;
                });

                final provider = context.read<SalesOrderProvider>();
                bool success = await provider.cancelSalesOrder(
                  _currentOrder.id!,
                  reason: reasonController.text.trim(),
                );

                if (!mounted) return;

                setState(() {
                  _isProcessing = false;
                  if (success) {
                    _currentOrder = _currentOrder.copyWith(status: "CANCELLED");
                  }
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? "Sales Order Cancelled"
                          : "Failed to Cancel Order",
                    ),
                  ),
                );
              },
              child: const Text("Cancel Order"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(_currentOrder.status);
    final isPending = _currentOrder.status.toUpperCase() == "PENDING";

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentOrder.orderNumber ?? "Sales Order"),
        centerTitle: true,
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary Card
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _currentOrder.orderNumber ?? "SO #${_currentOrder.id}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Text(
                                  _currentOrder.status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 25),

                          if (_currentOrder.customerName != null) ...[
                            Row(
                              children: [
                                const Icon(Icons.person,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  "Customer: ${_currentOrder.customerName}",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],

                          if (_currentOrder.customerEmail != null) ...[
                            Row(
                              children: [
                                const Icon(Icons.email,
                                    size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  "Email: ${_currentOrder.customerEmail}",
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],

                          if (_currentOrder.shippingAddress != null) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on,
                                    size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Address: ${_currentOrder.shippingAddress}",
                                    style: TextStyle(color: Colors.grey[700]),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],

                          if (_currentOrder.orderDate != null) ...[
                            Row(
                              children: [
                                const Icon(Icons.calendar_today,
                                    size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  "Date: ${_currentOrder.orderDate}",
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Receipt Line Items
                  const Text(
                    "Purchased Items",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (_currentOrder.items.isEmpty)
                    const Text("No items breakdown available.")
                  else
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _currentOrder.items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = _currentOrder.items[index];
                          return ListTile(
                            title: Text(
                              item.productName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "${item.quantity} x \$${item.unitPrice.toStringAsFixed(2)}",
                            ),
                            trailing: Text(
                              "\$${item.totalPrice.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Revenue / Total Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Order Revenue",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "\$${_currentOrder.totalAmount.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_currentOrder.notes != null &&
                      _currentOrder.notes!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      "Notes / Instructions",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _currentOrder.notes!,
                      style: TextStyle(color: Colors.grey[800]),
                    ),
                  ],

                  // Actions
                  if (isPending) ...[
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              icon: const Icon(Icons.local_shipping),
                              label: const Text("Dispatch Order"),
                              onPressed: _dispatchOrder,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              icon: const Icon(Icons.cancel),
                              label: const Text("Cancel Order"),
                              onPressed: _showCancelDialog,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
