import '../../../core/utils/type_parser.dart';

class Supplier {
  final int? id;
  final String companyName;
  final String supplierName;
  final String? gstNumber;
  final String? city;
  final String? contactPerson;
  final String? email;
  final String? phone;
  final String? address;
  final bool active;

  Supplier({
    this.id,
    required this.companyName,
    String? supplierName,
    this.gstNumber,
    this.city,
    this.contactPerson,
    this.email,
    this.phone,
    this.address,
    this.active = true,
  }) : supplierName = supplierName ?? companyName;

  factory Supplier.fromJson(Map<String, dynamic> json) {
    String compName = TypeParser.parseString(
          json["companyName"] ?? json["supplierName"] ?? json["name"],
        ) ??
        "";
    return Supplier(
      id: TypeParser.parseInt(json["supplierId"] ?? json["id"]),
      companyName: compName,
      supplierName: TypeParser.parseString(json["supplierName"]) ?? compName,
      gstNumber: TypeParser.parseString(json["gstNumber"] ?? json["gstin"] ?? json["gst"]),
      city: TypeParser.parseString(json["city"]),
      contactPerson: TypeParser.parseString(json["contactPerson"] ?? json["contactName"]),
      email: TypeParser.parseString(json["email"]),
      phone: TypeParser.parseString(json["mobile"] ?? json["phone"] ?? json["contactNumber"]),
      address: TypeParser.parseString(json["address"]),
      active: TypeParser.parseBool(json["active"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "supplierId": id,
      if (id != null) "id": id,
      "companyName": companyName,
      "supplierName": companyName,
      "name": companyName,
      if (gstNumber != null) "gstNumber": gstNumber,
      if (city != null) "city": city,
      if (contactPerson != null) "contactPerson": contactPerson,
      if (email != null) "email": email,
      if (phone != null) "mobile": phone,
      if (phone != null) "phone": phone,
      if (address != null) "address": address,
      "active": active,
    };
  }

  Supplier copyWith({
    int? id,
    String? companyName,
    String? supplierName,
    String? gstNumber,
    String? city,
    String? contactPerson,
    String? email,
    String? phone,
    String? address,
    bool? active,
  }) {
    return Supplier(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      supplierName: supplierName ?? this.supplierName,
      gstNumber: gstNumber ?? this.gstNumber,
      city: city ?? this.city,
      contactPerson: contactPerson ?? this.contactPerson,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      active: active ?? this.active,
    );
  }
}
