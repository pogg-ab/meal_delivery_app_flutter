// lib/blocs/cart/cart_state.dart
part of 'cart_bloc.dart';

sealed class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {} // If cart operations are async

class CartLoaded extends CartState {
  final List<CartItem> items;
  final double totalAmount;

  CartLoaded({required this.items, required this.totalAmount});
}

class CartError extends CartState {
  final String message;
  CartError({required this.message});
}
