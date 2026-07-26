import '../../../core/utils/type_parser.dart';
import 'purchase_order_item.dart';

class PurchaseOrder {
  final int? id;
  final String? orderNumber;
  final int? supplierId;
  final String? supplierName;
  final int? warehouseId;
  final int? createdBy;
  final String status;
  final String? orderDate;
  final double totalAmount;
  final List<PurchaseOrderItem> items;
  final String? notes;

  PurchaseOrder({
    this.id,
    this.orderNumber,
    this.supplierId,
    this.supplierName,
    this.warehouseId = 1,
    this.createdBy,
    this.status = 'PENDING',
    this.orderDate,
    required this.totalAmount,
    required this.items,
    this.notes,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    List<PurchaseOrderItem> itemList = [];
    if (json["items"] != null && json["items"] is List) {
      itemList = (json["items"] as List)
          .map((e) => PurchaseOrderItem.fromJson(e))
          .toList();
    }

    int? orderIdVal = TypeParser.parseInt(json["id"] ?? json["orderId"] ?? json["order_id"]);
    double computedTotal = TypeParser.parseDouble(
          json["totalAmount"] ?? json["total_amount"] ?? json["total"],
        ) ??
        itemList.fold(0.0, (sum, item) => sum + item.totalPrice);

    return PurchaseOrder(
      id: orderIdVal,
      orderNumber: TypeParser.parseString(json["orderNumber"] ?? json["poNumber"]) ??
          (orderIdVal != null ? "PO-$orderIdVal" : null),
      supplierId: TypeParser.parseInt(json["supplierId"] ?? json["supplier_id"] ?? json["supplier"]?["id"]),
      supplierName: TypeParser.parseString(
        json["supplierName"] ??
            json["supplier"]?["companyName"] ??
            json["supplier"]?["supplierName"] ??
            json["supplier"]?["name"],
      ),
      warehouseId: TypeParser.parseInt(json["warehouseId"] ?? json["warehouse_id"]) ?? 1,
      createdBy: TypeParser.parseInt(json["createdBy"] ?? json["created_by"]),
      status: (TypeParser.parseString(json["status"]) ?? "PENDING").toUpperCase(),
      orderDate: TypeParser.parseString(json["createdAt"] ?? json["created_at"] ?? json["orderDate"]),
      totalAmount: computedTotal,
      items: itemList,
      notes: TypeParser.parseString(json["notes"] ?? json["remarks"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "id": id,
      "supplierId": supplierId,
      "warehouseId": warehouseId ?? 1,
      "totalAmount": totalAmount,
      "status": status,
      "items": items.map((i) => i.toJson()).toList(),
    };
  }

  PurchaseOrder copyWith({
    int? id,
    String? orderNumber,
    int? supplierId,
    String? supplierName,
    int? warehouseId,
    int? createdBy,
    String? status,
    String? orderDate,
    double? totalAmount,
    List<PurchaseOrderItem>? items,
    String? notes,
  }) {
    return PurchaseOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      warehouseId: warehouseId ?? this.warehouseId,
      createdBy: createdBy ?? this.createdBy,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      totalAmount: totalAmount ?? this.totalAmount,
      items: items ?? this.items,
      notes: notes ?? this.notes,
    );
  }
}
