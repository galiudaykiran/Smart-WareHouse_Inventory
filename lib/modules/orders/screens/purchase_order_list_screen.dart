import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/purchase_order.dart';
import '../provider/purchase_order_provider.dart';
import 'create_edit_purchase_order_screen.dart';
import 'purchase_order_detail_screen.dart';

import '../../authentication/provider/auth_provider.dart';
import '../../authentication/screens/login_screen.dart';

class PurchaseOrderListScreen extends StatefulWidget {
  final bool isNestedInTab;
  const PurchaseOrderListScreen({super.key, this.isNestedInTab = false});

  @override
  State<PurchaseOrderListScreen> createState() =>
      _PurchaseOrderListScreenState();
}

class _PurchaseOrderListScreenState extends State<PurchaseOrderListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<PurchaseOrderProvider>().fetchPurchaseOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PurchaseOrderProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: widget.isNestedInTab
          ? null
          : AppBar(
              backgroundColor: const Color(0xFFF8FAFC),
              elevation: 0,
              title: const Text("Purchase Orders"),
              centerTitle: true,
              actions: [
                IconButton(
                  tooltip: "Logout",
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    final authProvider = context.read<AuthProvider>();
                    await authProvider.logout();

                    if (!context.mounted) return;

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
      body: Column(
        children: [
          // Filter & Search Header
          Container(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search by PO # or Supplier Name...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              provider.searchOrders("");
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                  ),
                  onChanged: (val) => provider.searchOrders(val),
                ),
                const SizedBox(height: 10),

                // Status Chips Row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _statusChip(provider, "ALL", "All Orders"),
                      const SizedBox(width: 8),
                      _statusChip(provider, "PENDING", "Pending"),
                      const SizedBox(width: 8),
                      _statusChip(provider, "APPROVED", "Approved"),
                      const SizedBox(width: 8),
                      _statusChip(provider, "REJECTED", "Rejected"),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Orders List
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: provider.refresh,
                    child: provider.orders.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shopping_bag_outlined,
                                    size: 60, color: Colors.grey),
                                SizedBox(height: 10),
                                Text(
                                  "No Purchase Orders Found",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: provider.orders.length,
                            itemBuilder: (context, index) {
                              final order = provider.orders[index];
                              return _buildOrderCard(context, provider, order);
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "fab_purchase_order",
        tooltip: "New Purchase Order",
        icon: const Icon(Icons.add),
        label: const Text("New Order"),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateEditPurchaseOrderScreen(),
            ),
          );

          if (result == true) {
            provider.fetchPurchaseOrders(isRefresh: true);
          }
        },
      ),
    );
  }

  Widget _statusChip(
    PurchaseOrderProvider provider,
    String statusKey,
    String label,
  ) {
    final isSelected = provider.selectedStatus == statusKey;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => provider.setStatusFilter(statusKey),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    PurchaseOrderProvider provider,
    PurchaseOrder order,
  ) {
    final statusColor = _getStatusColor(order.status);
    final isPending = order.status.toUpperCase() == "PENDING";

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PurchaseOrderDetailScreen(order: order),
            ),
          );

          if (result == true) {
            provider.fetchPurchaseOrders(isRefresh: true);
          }
        },
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              order.orderNumber ?? "PO #${order.id}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                order.status,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (order.supplierName != null)
              Text("Supplier: ${order.supplierName}"),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Items: ${order.items.length}",
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  "\$${order.totalAmount.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text("Approve"),
                    onPressed: () async {
                      bool success = await provider.approvePurchaseOrder(order.id!);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? "Order Approved" : "Approval Failed",
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text("Reject"),
                    onPressed: () async {
                      bool success = await provider.rejectPurchaseOrder(order.id!);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? "Order Rejected" : "Rejection Failed",
                            ),
                          ),
                        );
                      }
                    },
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
