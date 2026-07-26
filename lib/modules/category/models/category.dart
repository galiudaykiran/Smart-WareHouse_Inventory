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
      id: json["id"],
      categoryName: json["categoryName"],
      description: json["description"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "categoryName": categoryName,
      "description": description,
    };
  }
}