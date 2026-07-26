import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/purchase_order.dart';
import '../provider/purchase_order_provider.dart';

class PurchaseOrderDetailScreen extends StatefulWidget {
  final PurchaseOrder order;

  const PurchaseOrderDetailScreen({
    super.key,
    required this.order,
  });

  @override
  State<PurchaseOrderDetailScreen> createState() =>
      _PurchaseOrderDetailScreenState();
}

class _PurchaseOrderDetailScreenState
    extends State<PurchaseOrderDetailScreen> {
  late PurchaseOrder _currentOrder;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case "APPROVED":
        return Colors.green;
      case "REJECTED":
      case "CANCELLED":
        return Colors.red;
      case "COMPLETED":
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  Future<void> _approveOrder() async {
    setState(() {
      _isProcessing = true;
    });

    final provider = context.read<PurchaseOrderProvider>();
    bool success = await provider.approvePurchaseOrder(_currentOrder.id!);

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      if (success) {
        _currentOrder = _currentOrder.copyWith(status: "APPROVED");
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? "Purchase Order Approved Successfully"
              : "Failed to Approve Order",
        ),
      ),
    );
  }

  void _showRejectDialog() {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Reject Purchase Order"),
          content: TextField(
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: "Enter rejection reason / remarks...",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(ctx);

                setState(() {
                  _isProcessing = true;
                });

                final provider = context.read<PurchaseOrderProvider>();
                bool success = await provider.rejectPurchaseOrder(
                  _currentOrder.id!,
                  reason: reasonController.text.trim(),
                );

                if (!mounted) return;

                setState(() {
                  _isProcessing = false;
                  if (success) {
                    _currentOrder = _currentOrder.copyWith(status: "REJECTED");
                  }
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? "Purchase Order Rejected"
                          : "Failed to Reject Order",
                    ),
                  ),
                );
              },
              child: const Text("Reject"),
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
        title: Text(_currentOrder.orderNumber ?? "Purchase Order"),
        centerTitle: true,
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Header Card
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
                                _currentOrder.orderNumber ?? "PO #${_currentOrder.id}",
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
                          if (_currentOrder.supplierName != null) ...[
                            Row(
                              children: [
                                const Icon(Icons.local_shipping,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  "Supplier: ${_currentOrder.supplierName}",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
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
                                    color: Colors.grey[700],
                                    fontSize: 14,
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

                  // Order Items Breakdown
                  const Text(
                    "Order Items",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (_currentOrder.items.isEmpty)
                    const Text("No items details available.")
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
                              "${item.quantity} units x \$${item.unitPrice.toStringAsFixed(2)}",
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

                  // Total Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Order Amount",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "\$${_currentOrder.totalAmount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_currentOrder.notes != null &&
                      _currentOrder.notes!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      "Notes / Remarks",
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

                  // Approval / Rejection Actions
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
                              icon: const Icon(Icons.check_circle),
                              label: const Text("Approve Order"),
                              onPressed: _approveOrder,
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
                              label: const Text("Reject Order"),
                              onPressed: _showRejectDialog,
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
