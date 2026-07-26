import '../../../core/utils/type_parser.dart';
import '../../product/models/product.dart';

class InventoryItem {
  final int? id;
  final int? productId;
  final String productName;
  final String? productSku;
  final int? warehouseId;
  final String? warehouseName;
  final int quantity;
  final int availableQuantity;
  final int damagedQuantity;
  final int reservedQuantity;
  final int minStockLevel;
  final String unit;
  final String? lastUpdated;
  final Product? product;

  InventoryItem({
    this.id,
    this.productId,
    required this.productName,
    this.productSku,
    this.warehouseId,
    this.warehouseName,
    required this.quantity,
    int? availableQuantity,
    this.damagedQuantity = 0,
    this.reservedQuantity = 0,
    this.minStockLevel = 0,
    this.unit = 'pcs',
    this.lastUpdated,
    this.product,
  }) : availableQuantity = availableQuantity ?? quantity;

  bool get isLowStock => quantity > 0 && (quantity <= minStockLevel || quantity <= 15);
  bool get isOutOfStock => quantity <= 0;

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    Product? parsedProduct;
    if (json["product"] != null && json["product"] is Map<String, dynamic>) {
      parsedProduct = Product.fromJson(json["product"]);
    }

    int availableQty = TypeParser.parseInt(
          json["availableQuantity"] ??
              json["available_quantity"] ??
              json["quantity"] ??
              json["currentStock"],
        ) ??
        0;

    int damagedQty = TypeParser.parseInt(
          json["damagedQuantity"] ?? json["damaged_quantity"],
        ) ??
        0;

    int reservedQty = TypeParser.parseInt(
          json["reservedQuantity"] ?? json["reserved_quantity"],
        ) ??
        0;

    return InventoryItem(
      id: TypeParser.parseInt(json["inventoryId"] ?? json["inventory_id"] ?? json["id"]),
      productId: TypeParser.parseInt(json["productId"] ?? json["product_id"]) ?? parsedProduct?.id,
      productName: TypeParser.parseString(
            json["productName"] ?? json["name"] ?? parsedProduct?.productName,
          ) ??
          "Unknown Product",
      productSku: TypeParser.parseString(json["productSku"] ?? json["sku"]) ?? parsedProduct?.sku,
      warehouseId: TypeParser.parseInt(
        json["warehouseId"] ?? json["warehouse_id"] ?? json["warehouse"]?["id"],
      ),
      warehouseName: TypeParser.parseString(
        json["warehouseName"] ??
            json["warehouse"]?["name"] ??
            json["warehouse"]?["warehouseName"],
      ),
      quantity: availableQty,
      availableQuantity: availableQty,
      damagedQuantity: damagedQty,
      reservedQuantity: reservedQty,
      minStockLevel: TypeParser.parseInt(
            json["minStockLevel"] ?? json["minimumStock"],
          ) ??
          parsedProduct?.minStockLevel ??
          0,
      unit: TypeParser.parseString(json["unit"]) ?? parsedProduct?.unit ?? "pcs",
      lastUpdated: TypeParser.parseString(
        json["updatedAt"] ??
            json["updated_at"] ??
            json["lastUpdated"] ??
            json["lastModifiedDate"],
      ),
      product: parsedProduct,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "inventoryId": id,
      if (id != null) "id": id,
      if (productId != null) "productId": productId,
      "productName": productName,
      if (productSku != null) "productSku": productSku,
      if (warehouseId != null) "warehouseId": warehouseId,
      if (warehouseName != null) "warehouseName": warehouseName,
      "quantity": quantity,
      "availableQuantity": availableQuantity,
      "damagedQuantity": damagedQuantity,
      "reservedQuantity": reservedQuantity,
      "minStockLevel": minStockLevel,
      "unit": unit,
      if (lastUpdated != null) "updatedAt": lastUpdated,
    };
  }

  InventoryItem copyWith({
    int? id,
    int? productId,
    String? productName,
    String? productSku,
    int? warehouseId,
    String? warehouseName,
    int? quantity,
    int? availableQuantity,
    int? damagedQuantity,
    int? reservedQuantity,
    int? minStockLevel,
    String? unit,
    String? lastUpdated,
    Product? product,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productSku: productSku ?? this.productSku,
      warehouseId: warehouseId ?? this.warehouseId,
      warehouseName: warehouseName ?? this.warehouseName,
      quantity: quantity ?? this.quantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      damagedQuantity: damagedQuantity ?? this.damagedQuantity,
      reservedQuantity: reservedQuantity ?? this.reservedQuantity,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      unit: unit ?? this.unit,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      product: product ?? this.product,
    );
  }
}
