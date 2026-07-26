import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../provider/category_provider.dart';

class AddCategoryScreen extends StatefulWidget {
  final Category? category;

  const AddCategoryScreen({
    super.key,
    this.category,
  });

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController categoryNameController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();


  @override
  void initState() {
    super.initState();

    if (widget.category != null) {
      categoryNameController.text = widget.category!.categoryName;
      descriptionController.text = widget.category!.description;
    }
  }
  @override
  void dispose() {
    categoryNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> saveCategory() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CategoryProvider>();

    final category = Category(
      id: widget.category?.id,
      categoryName: categoryNameController.text.trim(),
      description: descriptionController.text.trim(),
    );

    bool success;

    if (widget.category == null) {
      success = await provider.addCategory(category);
    } else {
      success = await provider.updateCategory(category);
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.category == null
                ? "Category Added Successfully"
                : "Category Updated Successfully",
          ),
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Operation Failed"),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category == null
              ? "Add Category"
              : "Edit Category",
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Form(
          key: _formKey,

          child: Column(
            children: [

              TextFormField(
                controller: categoryNameController,
                decoration: const InputDecoration(
                  labelText: "Category Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter Category Name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton(
                  onPressed: saveCategory,
                  child: const Text("Save"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}