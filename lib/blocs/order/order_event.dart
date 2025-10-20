// lib/blocs/order/order_event.dart (New File)

abstract class OrderEvent {}

class FetchOrders extends OrderEvent {}

class CancelOrder extends OrderEvent {
  final String orderId;

  CancelOrder(this.orderId);
}