// lib/blocs/cart/cart_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:uuid/uuid.dart'; // For generating unique IDs for cart items

import 'package:meal_ordering_app/models/menu_item.dart'; // Import MenuItem
import 'package:meal_ordering_app/models/cart_item.dart'; // Import CartItem
// Import other necessary models/repositories if needed

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  // Keep track of all unique cart items and their quantities
  final List<CartItem> _cartItems = [];
  double _totalAmount = 0.0;

  CartBloc() : super(CartInitial()) {
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<UpdateItemQuantity>(_onUpdateItemQuantity);
    on<ClearCart>(_onClearCart);
  }

  Future<void> _onAddToCart(AddToCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      // Calculate the price for this specific item instance
      double itemPrice = event.menuItem.basePrice;

      // Add prices for selected options (this logic can be complex if options are grouped)
      // For simplicity, let's assume we iterate through all options and find prices.
      for (var group in event.menuItem.optionGroups) {
        for (var option in group.options) {
          // Check if this option was selected by the user
          if (event.selectedOptions.contains(option.name)) {
            itemPrice += option.price;
          }
        }
      }

      final double totalPriceForItem = itemPrice * event.quantity;

      // Create a unique ID for this cart item
      final uuid = Uuid();
      final cartItemId = uuid.v4(); // Generate a unique ID

      final newItem = CartItem(
        id: cartItemId,
        menuItem: event.menuItem,
        quantity: event.quantity,
        selectedOptions: event.selectedOptions,
        specialInstructions: event.specialInstructions,
        price: totalPriceForItem,
      );

      _cartItems.add(newItem);
      _totalAmount += totalPriceForItem;

      emit(CartLoaded(items: List.from(_cartItems), totalAmount: _totalAmount));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onRemoveFromCart(
    RemoveFromCart event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    try {
      final itemToRemove = _cartItems.firstWhere(
        (item) => item.id == event.cartItemId,
      );
      _totalAmount -= itemToRemove.price; // Subtract item's price from total
      _cartItems.removeWhere((item) => item.id == event.cartItemId);
      emit(CartLoaded(items: List.from(_cartItems), totalAmount: _totalAmount));
    } catch (e) {
      emit(
        CartError(message: "Item not found or error removing: ${e.toString()}"),
      );
    }
  }

  Future<void> _onUpdateItemQuantity(
    UpdateItemQuantity event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    try {
      final itemIndex = _cartItems.indexWhere(
        (item) => item.id == event.cartItemId,
      );
      if (itemIndex != -1) {
        final oldItem = _cartItems[itemIndex];
        // Recalculate price for the updated quantity
        final double pricePerUnit =
            oldItem.price /
            oldItem.quantity; // Base price for one item with its options
        final double newItemPrice = pricePerUnit * event.newQuantity;

        _totalAmount =
            _totalAmount - oldItem.price + newItemPrice; // Adjust total

        _cartItems[itemIndex] = CartItem(
          id: oldItem.id,
          menuItem: oldItem.menuItem,
          quantity: event.newQuantity,
          selectedOptions: oldItem.selectedOptions,
          specialInstructions: oldItem.specialInstructions,
          price: newItemPrice,
        );

        // If new quantity is 0 or less, remove the item
        if (event.newQuantity <= 0) {
          _cartItems.removeAt(itemIndex);
        }

        emit(
          CartLoaded(items: List.from(_cartItems), totalAmount: _totalAmount),
        );
      } else {
        emit(CartError(message: "Item not found in cart to update."));
      }
    } catch (e) {
      emit(CartError(message: "Error updating item quantity: ${e.toString()}"));
    }
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      _cartItems.clear();
      _totalAmount = 0.0;
      emit(CartLoaded(items: List.from(_cartItems), totalAmount: _totalAmount));
    } catch (e) {
      emit(CartError(message: "Error clearing cart: ${e.toString()}"));
    }
  }
}
