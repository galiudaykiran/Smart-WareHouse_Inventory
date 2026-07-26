import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/inventory_item.dart';
import '../provider/inventory_provider.dart';
import 'inventory_history_screen.dart';
import 'stock_action_screen.dart';

import '../../authentication/provider/auth_provider.dart';
import '../../authentication/screens/login_screen.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({super.key});

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<InventoryProvider>().fetchInventory();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showStockActionMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.add_circle, color: Colors.green),
                title: const Text("Add Stock"),
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateToStockAction(StockActionType.add);
                },
              ),
              ListTile(
                leading: const Icon(Icons.remove_circle, color: Colors.red),
                title: const Text("Remove Stock"),
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateToStockAction(StockActionType.remove);
                },
              ),
              ListTile(
                leading: const Icon(Icons.swap_horiz, color: Colors.blue),
                title: const Text("Transfer Stock"),
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateToStockAction(StockActionType.transfer);
                },
              ),
              ListTile(
                leading: const Icon(Icons.tune, color: Colors.orange),
                title: const Text("Stock Adjustment"),
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateToStockAction(StockActionType.adjust);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _navigateToStockAction(StockActionType action) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StockActionScreen(initialAction: action),
      ),
    );

    if (result == true && mounted) {
      context.read<InventoryProvider>().fetchInventory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: const Text("Stock Inventory"),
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
                    hintText: "Search stock by product name, SKU or warehouse...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              provider.searchInventory("");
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
                  onChanged: (val) => provider.searchInventory(val),
                ),
                const SizedBox(height: 10),

                // Filter Mode Chips Row
                Row(
                  children: [
                    FilterChip(
                      label: const Text("All Stock"),
                      selected: provider.filterMode == InventoryFilterMode.all,
                      onSelected: (_) {
                        provider.setFilterMode(InventoryFilterMode.all);
                      },
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text("Low Stock"),
                      selected:
                          provider.filterMode == InventoryFilterMode.lowStock,
                      selectedColor: Colors.orange.shade100,
                      onSelected: (_) {
                        provider.setFilterMode(InventoryFilterMode.lowStock);
                      },
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text("Out of Stock"),
                      selected:
                          provider.filterMode == InventoryFilterMode.outOfStock,
                      selectedColor: Colors.red.shade100,
                      onSelected: (_) {
                        provider.setFilterMode(InventoryFilterMode.outOfStock);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Inventory Items List
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: provider.refresh,
                    child: provider.inventoryItems.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.storage_outlined,
                                    size: 60, color: Colors.grey),
                                SizedBox(height: 10),
                                Text(
                                  "No Inventory Entries Found",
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
                            itemCount: provider.inventoryItems.length,
                            itemBuilder: (context, index) {
                              final item = provider.inventoryItems[index];
                              return _buildInventoryCard(context, item);
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "fab_inventory",
        tooltip: "Stock Movements / Actions",
        child: const Icon(Icons.swap_vert),
        onPressed: () => _showStockActionMenu(context),
      ),
    );
  }

  Widget _buildInventoryCard(BuildContext context, InventoryItem item) {
    final isOutOfStock = item.quantity <= 0;
    final isLowStock = !isOutOfStock && item.quantity <= item.minStockLevel;

    Color badgeColor = Colors.green;
    String badgeText = "In Stock";

    if (isOutOfStock) {
      badgeColor = Colors.red;
      badgeText = "Out of Stock";
    } else if (isLowStock) {
      badgeColor = Colors.orange;
      badgeText = "Low Stock";
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Name & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.productName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: badgeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Row 2: SKU & Warehouse
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (item.productSku != null && item.productSku!.isNotEmpty)
                  Text(
                    "SKU: ${item.productSku}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                if (item.warehouseName != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warehouse, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        item.warehouseName!,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
              ],
            ),
            const Divider(height: 20),

            // Row 3: Stock Metrics & History Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(Icons.storage, size: 18, color: Colors.blue),
                      Text(
                        "${item.quantity} ${item.unit}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "(Min: ${item.minStockLevel})",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (item.productId != null)
                  TextButton.icon(
                    icon: const Icon(Icons.history, size: 16),
                    label: const Text("History"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InventoryHistoryScreen(
                            productId: item.productId!,
                            productName: item.productName,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
