import '../../../core/utils/type_parser.dart';

class InventoryHistory {
  final int? id;
  final int? productId;
  final String? productName;
  final String movementType;
  final int quantity;
  final int? sourceWarehouseId;
  final int? targetWarehouseId;
  final String? sourceWarehouse;
  final String? targetWarehouse;
  final String? reason;
  final String? timestamp;
  final String? performedBy;

  InventoryHistory({
    this.id,
    this.productId,
    this.productName,
    required this.movementType,
    required this.quantity,
    this.sourceWarehouseId,
    this.targetWarehouseId,
    this.sourceWarehouse,
    this.targetWarehouse,
    this.reason,
    this.timestamp,
    this.performedBy,
  });

  factory InventoryHistory.fromJson(Map<String, dynamic> json) {
    int? fromWh = TypeParser.parseInt(json["warehouseFrom"] ?? json["warehouse_from"] ?? json["fromWarehouseId"]);
    int? toWh = TypeParser.parseInt(json["warehouseTo"] ?? json["warehouse_to"] ?? json["toWarehouseId"]);

    return InventoryHistory(
      id: TypeParser.parseInt(json["movementId"] ?? json["movement_id"] ?? json["id"]),
      productId: TypeParser.parseInt(json["productId"] ?? json["product_id"] ?? json["product"]?["id"]),
      productName: TypeParser.parseString(json["productName"] ?? json["product"]?["productName"]),
      movementType: (TypeParser.parseString(
                json["movementType"] ?? json["movement_type"] ?? json["type"],
              ) ??
              "IN")
          .toUpperCase(),
      quantity: TypeParser.parseInt(json["quantity"]) ?? 0,
      sourceWarehouseId: fromWh,
      targetWarehouseId: toWh,
      sourceWarehouse: TypeParser.parseString(
        json["sourceWarehouse"] ??
            json["fromWarehouse"] ??
            (fromWh != null ? "WH #$fromWh" : null),
      ),
      targetWarehouse: TypeParser.parseString(
        json["targetWarehouse"] ??
            json["toWarehouse"] ??
            (toWh != null ? "WH #$toWh" : null),
      ),
      reason: TypeParser.parseString(json["reason"] ?? json["remarks"] ?? json["notes"]),
      timestamp: TypeParser.parseString(
        json["createdAt"] ?? json["created_at"] ?? json["timestamp"] ?? json["createdDate"],
      ),
      performedBy: TypeParser.parseString(json["userId"] ?? json["user_id"] ?? json["user"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "movementId": id,
      if (id != null) "id": id,
      if (productId != null) "productId": productId,
      if (productName != null) "productName": productName,
      "movementType": movementType,
      "quantity": quantity,
      if (sourceWarehouseId != null) "warehouseFrom": sourceWarehouseId,
      if (targetWarehouseId != null) "warehouseTo": targetWarehouseId,
      if (reason != null) "reason": reason,
      if (timestamp != null) "createdAt": timestamp,
    };
  }
}
