// lib/models/menu_item.dart (Fully Updated)

class MenuItem {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final bool isAvailable;
  final String? imageUrl; // Image URL is nullable in the API

  // Placeholder for compatibility with your existing MenuItemDetailSheet
  // In a real app, you'd fetch these from another endpoint.
  final List<OptionGroup> optionGroups = const [];

  MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.isAvailable,
    this.imageUrl,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] ?? '',
      categoryId: json['category_id'] ?? '',
      name: json['name'] ?? 'Unnamed Item',
      description: json['description'] ?? 'No description available.',
      // The API returns price as a string, so we must parse it.
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      isAvailable: json['is_available'] ?? false,
      imageUrl: json['image_url'],
    );
  }
}

// These classes are likely used by your MenuItemDetailSheet.
// Keep them here for now for compatibility.
class OptionGroup {
  final String name;
  final List<OptionItem> options;
  const OptionGroup({required this.name, required this.options});
}

class OptionItem {
  final String name;
  final double price;
  final bool isDefault;
  const OptionItem({
    required this.name,
    required this.price,
    this.isDefault = false,
  });
}
