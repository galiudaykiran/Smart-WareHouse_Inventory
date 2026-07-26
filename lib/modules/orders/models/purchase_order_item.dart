import '../../../core/utils/type_parser.dart';

class PurchaseOrderItem {
  final int? id;
  final int? productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  PurchaseOrderItem({
    this.id,
    this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    double? totalPrice,
  }) : totalPrice = totalPrice ?? (quantity * unitPrice);

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json) {
    int qty = TypeParser.parseInt(json["quantity"]) ?? 1;
    double price = TypeParser.parseDouble(json["price"] ?? json["unitPrice"]) ?? 0.0;
    double calcTotal = TypeParser.parseDouble(json["totalPrice"] ?? json["total"] ?? json["subtotal"]) ?? (qty * price);

    return PurchaseOrderItem(
      id: TypeParser.parseInt(json["id"]),
      productId: TypeParser.parseInt(json["productId"] ?? json["product_id"] ?? json["product"]?["id"]),
      productName: TypeParser.parseString(
            json["productName"] ?? json["product"]?["productName"],
          ) ??
          "Product #${json["productId"] ?? ''}",
      quantity: qty,
      unitPrice: price,
      totalPrice: calcTotal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "id": id,
      "productId": productId,
      "quantity": quantity,
      "price": unitPrice,
    };
  }

  PurchaseOrderItem copyWith({
    int? id,
    int? productId,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
  }) {
    return PurchaseOrderItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}
