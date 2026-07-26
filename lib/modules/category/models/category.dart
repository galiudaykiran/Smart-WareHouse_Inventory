import '../../../core/utils/type_parser.dart';

class Category {
  final int? id;
  final String categoryName;
  final String description;

  Category({
    this.id,
    required this.categoryName,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: TypeParser.parseInt(json["id"] ?? json["categoryId"] ?? json["category_id"]),
      categoryName: TypeParser.parseString(json["categoryName"] ?? json["category_name"] ?? json["name"]) ?? "",
      description: TypeParser.parseString(json["description"]) ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "id": id,
      if (id != null) "categoryId": id,
      "categoryName": categoryName,
      "name": categoryName,
      "description": description,
    };
  }
}