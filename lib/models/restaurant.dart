// lib/models/restaurant.dart (Fully Updated)

class Restaurant {
  final String id;
  final String name;
  final String ownerId;
  final bool isActive;

  // Fields your UI expects but the API doesn't provide.
  // We'll use static placeholders.
  final String imageUrl =
      'assets/images/placeholder_restaurant.png'; // Make sure you have a placeholder image asset
  final double rating = 4.5; // Static rating
  final double deliveryTime = 30; // Static delivery time
  final String cuisine = 'Varies'; // Static cuisine
  final String deal = '10% off on first order'; // Static deal

  Restaurant({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.isActive,
  });

  // Factory constructor to create a Restaurant from JSON
  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unnamed Restaurant',
      ownerId: json['owner_id'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }
}
