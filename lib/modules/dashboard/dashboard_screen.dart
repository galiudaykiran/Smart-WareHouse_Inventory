import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../authentication/provider/auth_provider.dart';
import '../authentication/screens/login_screen.dart';
import '../category/screens/category_list_screen.dart';
import '../product/screens/product_list_screen.dart';
import '../supplier/screens/supplier_list_screen.dart';
import '../inventory/screens/inventory_list_screen.dart';
import '../orders/screens/purchase_order_list_screen.dart';
import '../orders/screens/sales_order_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    ProductListScreen(),
    CategoryListScreen(),
    SupplierListScreen(),
    InventoryListScreen(),
    _OrdersTabScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2),
              label: "Products",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category_outlined),
              activeIcon: Icon(Icons.category),
              label: "Categories",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined),
              activeIcon: Icon(Icons.local_shipping),
              label: "Suppliers",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storage_outlined),
              activeIcon: Icon(Icons.storage),
              label: "Inventory",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              activeIcon: Icon(Icons.shopping_cart),
              label: "Orders",
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersTabScreen extends StatelessWidget {
  const _OrdersTabScreen();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF8FAFC),
          elevation: 0,
          title: const Text("Order Management"),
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
          bottom: const TabBar(
            labelColor: Color(0xFF2563EB),
            unselectedLabelColor: Color(0xFF64748B),
            indicatorColor: Color(0xFF2563EB),
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            tabs: [
              Tab(
                icon: Icon(Icons.shopping_bag_outlined),
                text: "Purchase Orders",
              ),
              Tab(
                icon: Icon(Icons.point_of_sale_outlined),
                text: "Sales Orders",
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PurchaseOrderListScreen(isNestedInTab: true),
            SalesOrderListScreen(isNestedInTab: true),
          ],
        ),
      ),
    );
  }
}