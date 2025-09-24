// lib/models/cart_item.dart
import 'package:meal_ordering_app/models/menu_item.dart'; // Import MenuItem model

class CartItem {
  final String
  id; // Unique ID for this item in the cart (e.g., generated or tied to menu item + options)
  final MenuItem menuItem;
  final int quantity;
  final List<String>
  selectedOptions; // E.g., ["Large", "Corn", "Cheese Cheddar"]
  final String? specialInstructions;
  final double price; // Total price for this item (quantity * (base + options))

  CartItem({
    required this.id,
    required this.menuItem,
    required this.quantity,
    this.selectedOptions = const [],
    this.specialInstructions,
    required this.price,
  });

  // You might want to add methods for updating quantity, calculating price, etc.
  // For now, this is a basic model.
}
