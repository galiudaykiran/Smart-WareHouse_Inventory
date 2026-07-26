import '../../../core/utils/type_parser.dart';

class SalesOrderItem {
  final int? id;
  final int? productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  SalesOrderItem({
    this.id,
    this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    double? totalPrice,
  }) : totalPrice = totalPrice ?? (quantity * unitPrice);

  factory SalesOrderItem.fromJson(Map<String, dynamic> json) {
    int qty = TypeParser.parseInt(json["quantity"]) ?? 1;
    double price = TypeParser.parseDouble(
          json["sellingPrice"] ??
              json["selling_price"] ??
              json["price"] ??
              json["unitPrice"],
        ) ??
        0.0;
    double calcTotal = TypeParser.parseDouble(
          json["subtotal"] ?? json["totalPrice"] ?? json["total"],
        ) ??
        (qty * price);

    return SalesOrderItem(
      id: TypeParser.parseInt(json["id"]),
      productId: TypeParser.parseInt(
          json["productId"] ?? json["product_id"] ?? json["product"]?["id"]),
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
      "sellingPrice": unitPrice,
      "selling_price": unitPrice,
      "unitPrice": unitPrice,
      "subtotal": totalPrice,
    };
  }

  SalesOrderItem copyWith({
    int? id,
    int? productId,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
  }) {
    return SalesOrderItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}
