// lib/models/category.dart (New File)

class Category {
  final String id;
  final String restaurantId;
  final String name;
  final String description;

  Category({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      restaurantId: json['restaurant_id'] ?? '',
      name: json['name'] ?? 'Unnamed Category',
      description: json['description'] ?? '',
    );
  }
}
