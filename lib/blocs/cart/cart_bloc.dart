// lib/blocs/cart/cart_bloc.dart (Fully Updated)

import 'package:bloc/bloc.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';

import 'package:meal_ordering_app/models/menu_item.dart';
import 'package:meal_ordering_app/models/cart_item.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final _logger = Logger();

  CartBloc() : super(CartInitial()) {
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<UpdateItemQuantity>(_onUpdateItemQuantity);
    on<ClearCart>(_onClearCart);
    on<PlaceOrder>(_onPlaceOrder); // ✅ Register the new event handler
  }

  // ✅ UPDATED to handle switching restaurants
  void _onAddToCart(AddToCart event, Emitter<CartState> emit) {
    final currentState = state;
    List<CartItem> currentItems = [];
    if (currentState is CartLoaded) {
      currentItems = currentState.items;
    }

    // Check if the cart has items from a different restaurant
    if (currentItems.isNotEmpty &&
        currentItems.first.restaurantId != event.restaurantId) {
      _logger.w("User is trying to add an item from a different restaurant.");
      emit(
        CartLoaded(
          items: currentItems,
          totalAmount: _calculateTotal(currentItems),
          showClearCartDialog: true, // Signal UI to show dialog
          newRestaurantName:
              "the new one", // You would pass the actual restaurant name here
        ),
      );
      return; // Stop processing this event until the user confirms
    }

    final newItem = CartItem(
      id: const Uuid().v4(),
      menuItem: event.menuItem,
      quantity: event.quantity,
      restaurantId: event.restaurantId,
      selectedOptions: event.selectedOptions,
      specialInstructions: event.specialInstructions,
    );

    final updatedItems = List<CartItem>.from(currentItems)..add(newItem);
    emit(
      CartLoaded(
        items: updatedItems,
        totalAmount: _calculateTotal(updatedItems),
      ),
    );
    _logger.i("Added '${event.menuItem.name}' to cart.");
  }

  void _onRemoveFromCart(RemoveFromCart event, Emitter<CartState> emit) {
    if (state is CartLoaded) {
      final currentItems = (state as CartLoaded).items;
      final updatedItems = currentItems
          .where((item) => item.id != event.cartItem.id)
          .toList();
      emit(
        CartLoaded(
          items: updatedItems,
          totalAmount: _calculateTotal(updatedItems),
        ),
      );
    }
  }

  void _onUpdateItemQuantity(
    UpdateItemQuantity event,
    Emitter<CartState> emit,
  ) {
    if (state is CartLoaded) {
      final currentItems = (state as CartLoaded).items;
      final updatedItems = currentItems.map((item) {
        if (item.id == event.cartItemId) {
          return item.copyWith(quantity: event.newQuantity);
        }
        return item;
      }).toList();
      emit(
        CartLoaded(
          items: updatedItems,
          totalAmount: _calculateTotal(updatedItems),
        ),
      );
    }
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    emit(CartLoaded(items: [], totalAmount: 0.0));
    _logger.i("Cart cleared.");
  }

  // ✅ NEW: Logic for placing the order
  Future<void> _onPlaceOrder(PlaceOrder event, Emitter<CartState> emit) async {
    final currentState = state;
    if (currentState is! CartLoaded || currentState.items.isEmpty) {
      _logger.w("PlaceOrder event dispatched but cart is empty.");
      return;
    }

    emit(
      OrderPlacementInProgress(
        items: currentState.items,
        totalAmount: currentState.totalAmount,
      ),
    );
    _logger.i("Placing order...");

    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');
      if (accessToken == null) throw Exception("User not authenticated.");

      // Prepare the "items" array for the API
      final apiItems = currentState.items
          .map(
            (item) => {
              "menu_item_id": item.menuItem.id,
              "quantity": item.quantity,
              "instructions": item.specialInstructions ?? "",
            },
          )
          .toList();

      // Prepare the full request body
      final body = {
        "items": apiItems,
        "restaurant_id": currentState.items.first.restaurantId,
        "instructions": event.instructions,
        "currency": "ETB", // Correct currency for Ethiopia
        "is_delivery": event.isDelivery,
      };

      _logger.d("Placing order with payload: ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse("http://72.60.90.233:8001/orders"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(body),
      );

      _logger.d(
        "Place Order Response - Status: ${response.statusCode}, Body: ${response.body}",
      );

      if (response.statusCode == 201) {
        final confirmationData = jsonDecode(response.body);
        _logger.i(
          "✅ Order placed successfully! Order ID: ${confirmationData['id']}",
        );
        emit(OrderPlacementSuccess(orderConfirmation: confirmationData));
      } else {
        throw Exception(
          "Failed to place order. Status code: ${response.statusCode}",
        );
      }
    } catch (e) {
      _logger.e("Exception during PlaceOrder", error: e);
      emit(
        OrderPlacementFailure(
          error: e.toString(),
          items: currentState.items,
          totalAmount: currentState.totalAmount,
        ),
      );
    }
  }

  // Helper to always have a single source for total calculation
  double _calculateTotal(List<CartItem> items) {
    return items.fold(0, (sum, item) => sum + item.totalPrice);
  }
}
