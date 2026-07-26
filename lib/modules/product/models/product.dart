import '../../../core/utils/type_parser.dart';
import '../../category/models/category.dart';

class Product {
  final int? id;
  final String productName;
  final String? sku;
  final String? barcode;
  final String description;
  final double price;
  final double? costPrice;
  final int quantity;
  final int minStockLevel;
  final String unit;
  final String? imageUrl;
  final String? stockStatus;
  final bool active;
  final int? categoryId;
  final String? categoryName;
  final Category? category;
  final int? supplierId;
  final String? supplierName;

  Product({
    this.id,
    required this.productName,
    this.sku,
    this.barcode,
    this.description = '',
    required this.price,
    this.costPrice,
    required this.quantity,
    this.minStockLevel = 0,
    this.unit = 'pcs',
    this.imageUrl,
    this.stockStatus,
    this.active = true,
    this.categoryId,
    this.categoryName,
    this.category,
    this.supplierId,
    this.supplierName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    Category? parsedCategory;
    if (json["category"] != null && json["category"] is Map<String, dynamic>) {
      parsedCategory = Category.fromJson(json["category"]);
    }

    String? parsedSupplierName;
    int? parsedSupplierId = TypeParser.parseInt(json["supplierId"] ?? json["supplier_id"]);
    if (json["supplier"] != null && json["supplier"] is Map<String, dynamic>) {
      parsedSupplierId = parsedSupplierId ??
          TypeParser.parseInt(json["supplier"]["supplierId"] ?? json["supplier"]["id"]);
      parsedSupplierName = TypeParser.parseString(
        json["supplier"]["companyName"] ??
            json["supplier"]["supplierName"] ??
            json["supplier"]["name"],
      );
    }

    int currentStockVal = TypeParser.parseInt(
          json["currentStock"] ??
              json["current_stock"] ??
              json["quantity"] ??
              json["stockQuantity"],
        ) ??
        0;

    int minStockVal = TypeParser.parseInt(
          json["minimumStock"] ??
              json["minimum_stock"] ??
              json["minStockLevel"] ??
              json["reorderLevel"],
        ) ??
        0;

    return Product(
      id: TypeParser.parseInt(json["productId"] ?? json["product_id"] ?? json["id"]),
      productName: TypeParser.parseString(
            json["productName"] ?? json["product_name"] ?? json["name"],
          ) ??
          "",
      sku: TypeParser.parseString(json["sku"]),
      barcode: TypeParser.parseString(json["barcode"]),
      description: TypeParser.parseString(json["description"]) ?? "",
      price: TypeParser.parseDouble(json["price"]) ?? 0.0,
      costPrice: TypeParser.parseDouble(json["costPrice"] ?? json["cost_price"]),
      quantity: currentStockVal,
      minStockLevel: minStockVal,
      unit: TypeParser.parseString(json["unit"]) ?? "pcs",
      imageUrl: TypeParser.parseString(json["imageUrl"] ?? json["image_url"] ?? json["imagePath"]),
      stockStatus: TypeParser.parseString(json["stockStatus"] ?? json["stock_status"]),
      active: TypeParser.parseBool(json["active"]),
      categoryId: TypeParser.parseInt(json["categoryId"] ?? json["category_id"]) ?? parsedCategory?.id,
      categoryName: TypeParser.parseString(json["categoryName"]) ?? parsedCategory?.categoryName,
      category: parsedCategory,
      supplierId: parsedSupplierId,
      supplierName: TypeParser.parseString(json["supplierName"]) ?? parsedSupplierName,
    );
  }

  Map<String, dynamic> toJson() {
    double effCostPrice = costPrice ?? price;
    int currStock = quantity;
    int minStock = minStockLevel;

    return {
      if (id != null) "productId": id,
      if (id != null) "id": id,
      "productName": productName,
      "name": productName,
      if (sku != null && sku!.isNotEmpty) "sku": sku,
      if (barcode != null && barcode!.isNotEmpty) "barcode": barcode,
      "description": description,
      "price": price,
      "costPrice": effCostPrice,
      "cost_price": effCostPrice,
      "currentStock": currStock,
      "current_stock": currStock,
      "quantity": currStock,
      "minimumStock": minStock,
      "minimum_stock": minStock,
      "minStockLevel": minStock,
      "unit": unit,
      if (imageUrl != null) "imageUrl": imageUrl,
      "active": active,
      if (categoryId != null) "categoryId": categoryId,
      if (categoryId != null) "category_id": categoryId,
      if (categoryId != null) "category": {"id": categoryId},
      if (supplierId != null) "supplierId": supplierId,
      if (supplierId != null) "supplier_id": supplierId,
      if (supplierId != null) "supplier": {"supplierId": supplierId, "id": supplierId},
    };
  }

  Product copyWith({
    int? id,
    String? productName,
    String? sku,
    String? barcode,
    String? description,
    double? price,
    double? costPrice,
    int? quantity,
    int? minStockLevel,
    String? unit,
    String? imageUrl,
    String? stockStatus,
    bool? active,
    int? categoryId,
    String? categoryName,
    Category? category,
    int? supplierId,
    String? supplierName,
  }) {
    return Product(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      description: description ?? this.description,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      quantity: quantity ?? this.quantity,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      unit: unit ?? this.unit,
      imageUrl: imageUrl ?? this.imageUrl,
      stockStatus: stockStatus ?? this.stockStatus,
      active: active ?? this.active,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      category: category ?? this.category,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
    );
  }
}
