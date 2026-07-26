import '../../../core/utils/type_parser.dart';
import 'sales_order_item.dart';

class SalesOrder {
  final int? id;
  final String? orderNumber;
  final String? customerName;
  final String? mobile;
  final String? customerEmail;
  final String? shippingAddress;
  final String status;
  final String? orderDate;
  final double totalAmount;
  final List<SalesOrderItem> items;
  final String? notes;

  SalesOrder({
    this.id,
    this.orderNumber,
    this.customerName,
    this.mobile,
    this.customerEmail,
    this.shippingAddress,
    this.status = 'PENDING',
    this.orderDate,
    required this.totalAmount,
    required this.items,
    this.notes,
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    List<SalesOrderItem> itemList = [];
    if (json["items"] != null && json["items"] is List) {
      itemList = (json["items"] as List)
          .map((e) => SalesOrderItem.fromJson(e))
          .toList();
    }

    int? orderIdVal = TypeParser.parseInt(json["id"] ?? json["orderId"] ?? json["order_id"]);
    double computedTotal = TypeParser.parseDouble(
          json["totalAmount"] ?? json["total_amount"] ?? json["total"],
        ) ??
        itemList.fold(0.0, (sum, item) => sum + item.totalPrice);

    return SalesOrder(
      id: orderIdVal,
      orderNumber: TypeParser.parseString(json["orderNumber"] ?? json["soNumber"]) ??
          (orderIdVal != null ? "SO-$orderIdVal" : null),
      customerName: TypeParser.parseString(
        json["customerName"] ?? json["customer_name"] ?? json["customer"]?["name"],
      ),
      mobile: TypeParser.parseString(
        json["mobile"] ?? json["phone"] ?? json["customer"]?["mobile"],
      ),
      customerEmail: TypeParser.parseString(json["customerEmail"] ?? json["email"]),
      shippingAddress: TypeParser.parseString(json["shippingAddress"] ?? json["address"]),
      status: (TypeParser.parseString(json["status"]) ?? "PENDING").toUpperCase(),
      orderDate: TypeParser.parseString(
        json["createdAt"] ?? json["created_at"] ?? json["orderDate"],
      ),
      totalAmount: computedTotal,
      items: itemList,
      notes: TypeParser.parseString(json["notes"] ?? json["remarks"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "id": id,
      "customerName": customerName ?? "",
      "mobile": mobile ?? "",
      "totalAmount": totalAmount,
      "status": status,
      "items": items.map((i) => i.toJson()).toList(),
    };
  }

  SalesOrder copyWith({
    int? id,
    String? orderNumber,
    String? customerName,
    String? mobile,
    String? customerEmail,
    String? shippingAddress,
    String? status,
    String? orderDate,
    double? totalAmount,
    List<SalesOrderItem>? items,
    String? notes,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      mobile: mobile ?? this.mobile,
      customerEmail: customerEmail ?? this.customerEmail,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      totalAmount: totalAmount ?? this.totalAmount,
      items: items ?? this.items,
      notes: notes ?? this.notes,
    );
  }
}
