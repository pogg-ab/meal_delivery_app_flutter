// lib/models/restaurant.dart
class Restaurant {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final double deliveryTime;
  final String cuisine; // Crucial for cuisine filtering
  final String deal;

  // Add a property for filtering, e.g., a price indicator or category
  // For now, let's simulate price with categories if needed, or assume
  // filtering will be done on the client-side mock data.
  // If we need to filter by price range specifically, we'd need a property here.
  // For simplicity, let's assume filtering by cuisine and "open now" status for now.

  Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.deliveryTime,
    this.cuisine = '',
    this.deal = '',
  });
}
