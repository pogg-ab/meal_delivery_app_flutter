// lib/models/cart_item.dart (Fully Updated)

import 'package:meal_ordering_app/models/menu_item.dart';

class CartItem {
  final String id;
  final MenuItem menuItem;
  final int quantity;
  final List<String> selectedOptions;
  final String? specialInstructions;

  // ✅ ADDED: We now store the restaurant ID with every item.
  final String restaurantId;

  CartItem({
    required this.id,
    required this.menuItem,
    required this.quantity,
    required this.restaurantId, // ✅ Make it required
    this.selectedOptions = const [],
    this.specialInstructions,
  });

  // A simple getter to calculate the total price for this cart item.
  double get totalPrice {
    // Note: The old 'price' field is removed. We calculate it dynamically.
    // This is simpler now because our new MenuItem has no option pricing.
    return menuItem.price * quantity;
  }

  // Helper method for updating quantity, returns a new instance
  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      menuItem: menuItem,
      restaurantId: restaurantId,
      quantity: quantity ?? this.quantity,
      selectedOptions: selectedOptions,
      specialInstructions: specialInstructions,
    );
  }
}
