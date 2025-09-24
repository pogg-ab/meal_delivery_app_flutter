// lib/blocs/cart/cart_event.dart
part of 'cart_bloc.dart';

sealed class CartEvent {}

// Event to add an item to the cart
class AddToCart extends CartEvent {
  final MenuItem menuItem;
  final int quantity;
  final List<String> selectedOptions;
  final String? specialInstructions;

  AddToCart({
    required this.menuItem,
    required this.quantity,
    this.selectedOptions = const [],
    this.specialInstructions,
  });
}

// Event to remove an item from the cart
class RemoveFromCart extends CartEvent {
  final String cartItemId; // ID of the item to remove

  RemoveFromCart({required this.cartItemId});
}

// Event to update the quantity of an item in the cart
class UpdateItemQuantity extends CartEvent {
  final String cartItemId;
  final int newQuantity;

  UpdateItemQuantity({required this.cartItemId, required this.newQuantity});
}

// Event to clear the entire cart
class ClearCart extends CartEvent {}
