// lib/blocs/cart/cart_event.dart (Fully Updated)

part of 'cart_bloc.dart';

sealed class CartEvent {}

class AddToCart extends CartEvent {
  final MenuItem menuItem;
  final int quantity;
  final List<String> selectedOptions;
  final String? specialInstructions;
  final String
  restaurantId; // ✅ ADDED: To know which restaurant this item is from

  AddToCart({
    required this.menuItem,
    required this.quantity,
    required this.restaurantId, // ✅ Make it required
    this.selectedOptions = const [],
    this.specialInstructions,
  });
}

class RemoveFromCart extends CartEvent {
  final CartItem cartItem; // Pass the whole item for easier removal
  RemoveFromCart(this.cartItem);
}

class UpdateItemQuantity extends CartEvent {
  final String cartItemId;
  final int newQuantity;
  UpdateItemQuantity({required this.cartItemId, required this.newQuantity});
}

class ClearCart extends CartEvent {}

// ✅ NEW EVENT for placing the order via the API
class PlaceOrder extends CartEvent {
  final String instructions;
  final bool isDelivery;

  PlaceOrder({this.instructions = '', required this.isDelivery});
}
