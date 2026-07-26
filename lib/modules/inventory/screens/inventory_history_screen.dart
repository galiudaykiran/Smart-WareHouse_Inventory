import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/inventory_provider.dart';

class InventoryHistoryScreen extends StatefulWidget {
  final int productId;
  final String productName;

  const InventoryHistoryScreen({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  State<InventoryHistoryScreen> createState() => _InventoryHistoryScreenState();
}

class _InventoryHistoryScreenState extends State<InventoryHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<InventoryProvider>().fetchHistory(widget.productId);
    });
  }

  Color _getMovementColor(String type) {
    final t = type.toUpperCase();
    if (t.contains("ADD") || t.contains("IN")) return Colors.green;
    if (t.contains("REMOVE") || t.contains("OUT")) return Colors.red;
    if (t.contains("TRANSFER")) return Colors.blue;
    return Colors.orange;
  }

  IconData _getMovementIcon(String type) {
    final t = type.toUpperCase();
    if (t.contains("ADD") || t.contains("IN")) return Icons.add_circle;
    if (t.contains("REMOVE") || t.contains("OUT")) return Icons.remove_circle;
    if (t.contains("TRANSFER")) return Icons.swap_horiz;
    return Icons.tune;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text("Stock History: ${widget.productName}"),
        centerTitle: true,
      ),
      body: provider.isLoadingHistory
          ? const Center(child: CircularProgressIndicator())
          : provider.historyList.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 60, color: Colors.grey),
                      SizedBox(height: 10),
                      Text(
                        "No stock movements recorded yet.",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: provider.historyList.length,
                  itemBuilder: (context, index) {
                    final item = provider.historyList[index];
                    final color = _getMovementColor(item.movementType);
                    final icon = _getMovementIcon(item.movementType);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.15),
                          child: Icon(icon, color: color),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.movementType,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                            Text(
                              "${item.quantity > 0 ? '+' : ''}${item.quantity}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item.sourceWarehouse != null ||
                                item.targetWarehouse != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                "Location: ${item.sourceWarehouse ?? ''} -> ${item.targetWarehouse ?? ''}",
                              ),
                            ],
                            if (item.reason != null && item.reason!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text("Notes: ${item.reason}"),
                            ],
                            if (item.timestamp != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                "Time: ${item.timestamp}",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
