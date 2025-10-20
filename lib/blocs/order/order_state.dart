// lib/blocs/order/order_state.dart (New File)

import '../../models/order_model.dart';

abstract class OrderState {}

class OrdersInitial extends OrderState {}

class OrdersLoading extends OrderState {}

class OrdersLoaded extends OrderState {
  final List<OrderModel> orders;
  OrdersLoaded({required this.orders});
}

class OrdersError extends OrderState {
  final String message;
  OrdersError({required this.message});
}

class OrderCancellationSuccess extends OrderState {}

class OrderCancellationFailure extends OrderState {
  final String message;
  OrderCancellationFailure({required this.message});
}