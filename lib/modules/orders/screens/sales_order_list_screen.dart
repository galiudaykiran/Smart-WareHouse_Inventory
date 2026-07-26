import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sales_order.dart';
import '../provider/sales_order_provider.dart';
import 'create_edit_sales_order_screen.dart';
import 'sales_order_detail_screen.dart';

import '../../authentication/provider/auth_provider.dart';
import '../../authentication/screens/login_screen.dart';

class SalesOrderListScreen extends StatefulWidget {
  final bool isNestedInTab;
  const SalesOrderListScreen({super.key, this.isNestedInTab = false});

  @override
  State<SalesOrderListScreen> createState() => _SalesOrderListScreenState();
}

class _SalesOrderListScreenState extends State<SalesOrderListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = context.read<SalesOrderProvider>();
      provider.fetchSalesOrders();
      provider.fetchRevenue();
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
      case "DISPATCHED":
        return Colors.green;
      case "CANCELLED":
      case "REJECTED":
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SalesOrderProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: widget.isNestedInTab
          ? null
          : AppBar(
              backgroundColor: const Color(0xFFF8FAFC),
              elevation: 0,
              title: const Text("Sales Orders"),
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
          // Total Revenue Analytics Banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade700, Colors.teal.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Revenue",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Sales & Fulfillments",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Text(
                  "\$${provider.totalRevenue.toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Search & Filter Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search by Sales Order # or Customer...",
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
                      _statusChip(provider, "ALL", "All Sales"),
                      const SizedBox(width: 8),
                      _statusChip(provider, "PENDING", "Pending"),
                      const SizedBox(width: 8),
                      _statusChip(provider, "DISPATCHED", "Dispatched"),
                      const SizedBox(width: 8),
                      _statusChip(provider, "CANCELLED", "Cancelled"),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sales Orders List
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
                                Icon(Icons.point_of_sale_outlined,
                                    size: 60, color: Colors.grey),
                                SizedBox(height: 10),
                                Text(
                                  "No Sales Orders Found",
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
        heroTag: "fab_sales_order",
        tooltip: "Create Sales Order",
        icon: const Icon(Icons.add),
        label: const Text("New Sales Order"),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateEditSalesOrderScreen(),
            ),
          );

          if (result == true) {
            provider.fetchSalesOrders(isRefresh: true);
          }
        },
      ),
    );
  }

  Widget _statusChip(
    SalesOrderProvider provider,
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
    SalesOrderProvider provider,
    SalesOrder order,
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
              builder: (_) => SalesOrderDetailScreen(order: order),
            ),
          );

          if (result == true) {
            provider.fetchSalesOrders(isRefresh: true);
          }
        },
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              order.orderNumber ?? "SO #${order.id}",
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
            if (order.customerName != null)
              Text("Customer: ${order.customerName}"),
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
                    color: Colors.teal,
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
                    icon: const Icon(Icons.local_shipping, size: 16),
                    label: const Text("Dispatch"),
                    onPressed: () async {
                      bool success = await provider.dispatchSalesOrder(order.id!);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? "Order Dispatched" : "Dispatch Failed",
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
                    label: const Text("Cancel"),
                    onPressed: () async {
                      bool success = await provider.cancelSalesOrder(order.id!);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? "Order Cancelled" : "Cancellation Failed",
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
