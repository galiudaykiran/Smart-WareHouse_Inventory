import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../category/models/category.dart';
import '../../category/provider/category_provider.dart';
import '../../supplier/models/supplier.dart';
import '../../supplier/provider/supplier_provider.dart';
import '../models/product.dart';
import '../provider/product_provider.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;

  const AddEditProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _barcodeController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _costPriceController;
  late TextEditingController _quantityController;
  late TextEditingController _minStockController;
  late TextEditingController _unitController;

  int? _selectedCategoryId;
  int? _selectedSupplierId;
  File? _pickedImageFile;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final p = widget.product;
    _nameController = TextEditingController(text: p?.productName ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _barcodeController = TextEditingController(text: p?.barcode ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _priceController = TextEditingController(
        text: p != null ? p.price.toString() : '');
    _costPriceController = TextEditingController(
        text: p?.costPrice != null ? p!.costPrice.toString() : '');
    _quantityController = TextEditingController(
        text: p != null ? p.quantity.toString() : '');
    _minStockController = TextEditingController(
        text: p != null ? p.minStockLevel.toString() : '5');
    _unitController = TextEditingController(text: p?.unit ?? 'pcs');
    _selectedCategoryId = p?.categoryId;
    _selectedSupplierId = p?.supplierId;

    Future.microtask(() {
      if (!mounted) return;
      final categoryProvider = context.read<CategoryProvider>();
      if (categoryProvider.categories.isEmpty) {
        categoryProvider.fetchCategories();
      }
      final supplierProvider = context.read<SupplierProvider>();
      if (supplierProvider.suppliers.isEmpty) {
        supplierProvider.fetchSuppliers();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (picked != null) {
        setState(() {
          _pickedImageFile = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint("Image picking error: $e");
    }
  }

  void _showImageSourceDialog() {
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
                leading: const Icon(Icons.photo_library),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSupplierId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a Supplier for the product")),
      );
      return;
    }

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a Category for the product")),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final provider = context.read<ProductProvider>();

    final double sellingPrice = double.parse(_priceController.text.trim());
    final double? parsedCost = double.tryParse(_costPriceController.text.trim());

    final productToSave = Product(
      id: widget.product?.id,
      productName: _nameController.text.trim(),
      sku: _skuController.text.trim().isEmpty ? null : _skuController.text.trim(),
      barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
      description: _descriptionController.text.trim(),
      price: sellingPrice,
      costPrice: parsedCost ?? sellingPrice,
      quantity: int.parse(_quantityController.text.trim()),
      minStockLevel: int.tryParse(_minStockController.text.trim()) ?? 0,
      unit: _unitController.text.trim().isEmpty ? 'pcs' : _unitController.text.trim(),
      imageUrl: widget.product?.imageUrl,
      categoryId: _selectedCategoryId,
      supplierId: _selectedSupplierId,
    );

    bool success;
    if (widget.product == null) {
      success = await provider.addProduct(productToSave, imageFile: _pickedImageFile);
    } else {
      success = await provider.updateProduct(productToSave, imageFile: _pickedImageFile);
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.product == null
                ? "Product Added Successfully"
                : "Product Updated Successfully",
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to save product"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().categories;
    final suppliers = context.watch<SupplierProvider>().suppliers;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? "Add Product" : "Edit Product"),
        centerTitle: true,
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Picker Section
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: _pickedImageFile != null
                                  ? Image.file(
                                      _pickedImageFile!,
                                      fit: BoxFit.cover,
                                    )
                                  : (widget.product?.imageUrl != null &&
                                          widget.product!.imageUrl!.isNotEmpty)
                                      ? CachedNetworkImage(
                                          imageUrl: widget.product!.imageUrl!,
                                          fit: BoxFit.cover,
                                          placeholder: (_, __) => const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                          errorWidget: (_, __, ___) => const Icon(
                                            Icons.inventory_2,
                                            size: 50,
                                            color: Colors.grey,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.add_a_photo,
                                          size: 40,
                                          color: Colors.grey,
                                        ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Theme.of(context).primaryColor,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.edit,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                onPressed: _showImageSourceDialog,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Product Name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Product Name *",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter product name";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),

                    // Row: SKU & Barcode
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _skuController,
                            decoration: const InputDecoration(
                              labelText: "SKU Code",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.qr_code),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _barcodeController,
                            decoration: const InputDecoration(
                              labelText: "Barcode",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.qr_code_scanner),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Supplier Dropdown
                    DropdownButtonFormField<int>(
                      value: suppliers.any((s) => s.id == _selectedSupplierId)
                          ? _selectedSupplierId
                          : null,
                      decoration: const InputDecoration(
                        labelText: "Supplier *",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.local_shipping),
                      ),
                      items: suppliers.map((Supplier sup) {
                        return DropdownMenuItem<int>(
                          value: sup.id,
                          child: Text(sup.companyName.isNotEmpty
                              ? sup.companyName
                              : sup.supplierName),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedSupplierId = val;
                        });
                      },
                      validator: (val) =>
                          val == null ? "Select a supplier" : null,
                    ),
                    const SizedBox(height: 15),

                    // Category Dropdown
                    DropdownButtonFormField<int>(
                      value: categories.any((c) => c.id == _selectedCategoryId)
                          ? _selectedCategoryId
                          : null,
                      decoration: const InputDecoration(
                        labelText: "Category *",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: categories.map((Category cat) {
                        return DropdownMenuItem<int>(
                          value: cat.id,
                          child: Text(cat.categoryName),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedCategoryId = val;
                        });
                      },
                      validator: (val) =>
                          val == null ? "Select a category" : null,
                    ),
                    const SizedBox(height: 15),

                    // Row: Selling Price & Cost Price
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: "Selling Price (\$) *",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Enter price";
                              }
                              if (double.tryParse(value.trim()) == null) {
                                return "Invalid price";
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: TextFormField(
                            controller: _costPriceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: "Cost Price (\$) *",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.money_off),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Row: Stock Qty & Min Stock & Unit
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Stock Qty *",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.storage),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Enter quantity";
                              }
                              if (int.tryParse(value.trim()) == null) {
                                return "Invalid qty";
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _minStockController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Min Stock Level",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.warning_amber),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Unit
                    TextFormField(
                      controller: _unitController,
                      decoration: const InputDecoration(
                        labelText: "Unit (e.g. pcs, kg, box)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.straighten),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: Text(
                          widget.product == null ? "Save Product" : "Update Product",
                          style: const TextStyle(fontSize: 16),
                        ),
                        onPressed: _saveProduct,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
