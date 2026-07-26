import 'package:flutter/material.dart';

import '../category/screens/category_list_screen.dart';

import '../authentication/screens/login_screen.dart';
import '../../core/storage/shared_pref_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Warehouse"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await SharedPrefService.clearSession();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [

            dashboardCard(
              context,
              Icons.category,
              "Categories",
              Colors.blue,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryListScreen(),
                  ),
                );
              },
            ),

            dashboardCard(
              context,
              Icons.inventory_2,
              "Products",
              Colors.green,
                  () {
                comingSoon(context);
              },
            ),

            dashboardCard(
              context,
              Icons.warehouse,
              "Warehouses",
              Colors.orange,
                  () {
                comingSoon(context);
              },
            ),

            dashboardCard(
              context,
              Icons.storage,
              "Inventory",
              Colors.deepPurple,
                  () {
                comingSoon(context);
              },
            ),

            dashboardCard(
              context,
              Icons.local_shipping,
              "Suppliers",
              Colors.teal,
                  () {
                comingSoon(context);
              },
            ),

            dashboardCard(
              context,
              Icons.swap_horiz,
              "Stock Movement",
              Colors.red,
                  () {
                comingSoon(context);
              },
            ),

            dashboardCard(
              context,
              Icons.shopping_cart,
              "Orders",
              Colors.brown,
                  () {
                comingSoon(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardCard(
      BuildContext context,
      IconData icon,
      String title,
      Color color,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              icon,
              size: 55,
              color: color,
            ),

            const SizedBox(height: 15),

            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Coming Soon..."),
      ),
    );
  }
}