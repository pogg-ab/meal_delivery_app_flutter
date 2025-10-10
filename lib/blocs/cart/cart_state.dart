// lib/blocs/cart/cart_state.dart (Fully Updated)

part of 'cart_bloc.dart';

sealed class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItem> items;
  final double totalAmount;
  // This flag will tell the UI to show a dialog
  final bool showClearCartDialog;
  final String? newRestaurantName;

  CartLoaded({
    required this.items,
    required this.totalAmount,
    this.showClearCartDialog = false,
    this.newRestaurantName,
  });

  CartLoaded copyWith({
    List<CartItem>? items,
    double? totalAmount,
    bool? showClearCartDialog,
    String? newRestaurantName,
  }) {
    return CartLoaded(
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      showClearCartDialog: showClearCartDialog ?? this.showClearCartDialog,
      newRestaurantName: newRestaurantName ?? this.newRestaurantName,
    );
  }
}

class CartError extends CartState {
  final String message;
  CartError({required this.message});
}

// ✅ NEW STATES for handling the order placement API call
class OrderPlacementInProgress extends CartLoaded {
  OrderPlacementInProgress({required super.items, required super.totalAmount});
}

class OrderPlacementSuccess extends CartState {
  final Map<String, dynamic> orderConfirmation;
  OrderPlacementSuccess({required this.orderConfirmation});
}

class OrderPlacementFailure extends CartLoaded {
  final String error;
  OrderPlacementFailure({
    required this.error,
    required super.items,
    required super.totalAmount,
  });
}
