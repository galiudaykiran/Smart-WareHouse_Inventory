import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/category_provider.dart';
import 'add_category_screen.dart';

import '../../authentication/provider/auth_provider.dart';
import '../../authentication/screens/login_screen.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<CategoryProvider>().fetchCategories();
    });
  }

  @override
  Widget build(BuildContext context) {

    final provider = context.watch<CategoryProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: const Text("Categories"),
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

      body: provider.isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : RefreshIndicator(
        onRefresh: provider.refresh,
        child: provider.categories.isEmpty
            ? const Center(
          child: Text("No Categories Found"),
        )
            : ListView.builder(
          itemCount: provider.categories.length,
          itemBuilder: (context, index) {

            final category = provider.categories[index];

            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),

              child: ListTile(

                title: Text(
                  category.categoryName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Text(category.description),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    IconButton(
                      icon: const Icon(Icons.edit),

                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddCategoryScreen(
                              category: category,
                            ),
                          ),
                        );

                        if (result == true) {
                          provider.fetchCategories();
                        }
                      },
                    ),









                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) {
                            return AlertDialog(
                              title: const Text("Delete Category"),
                              content: Text(
                                "Are you sure you want to delete '${category.categoryName}'?",
                              ),
                              actions: [

                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Cancel"),
                                ),

                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () async {

                                    Navigator.pop(context);

                                    bool success =
                                    await provider.deleteCategory(category.id!);

                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          success
                                              ? "Category Deleted Successfully"
                                              : "Delete Failed",
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text("Delete"),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),

      floatingActionButton: FloatingActionButton(
        heroTag: "fab_category",
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddCategoryScreen(),
            ),
          );

          if (result == true) {
            provider.fetchCategories();
          }
        },
      ),
    );
  }
}