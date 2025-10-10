// lib/models/order_model.dart (New File)

import 'order_item_model.dart';

class OrderModel {
  final String id;
  final String customerId;
  final String restaurantId;
  final String status; // e.g., "PENDING"
  final String paymentStatus;
  final double totalAmount;
  final String currency;
  final String? instructions;
  final bool isDelivery;
  final List<OrderItemModel> items;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.restaurantId,
    required this.status,
    required this.paymentStatus,
    required this.totalAmount,
    required this.currency,
    this.instructions,
    required this.isDelivery,
    required this.items,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var itemsList = (json['items'] as List<dynamic>?) ?? [];
    List<OrderItemModel> parsedItems = itemsList
        .map((i) => OrderItemModel.fromJson(i))
        .toList();

    return OrderModel(
      id: json['id'] ?? '',
      customerId: json['customer_id'] ?? '',
      restaurantId: json['restaurant_id'] ?? '',
      status: json['status'] ?? 'UNKNOWN',
      paymentStatus: json['payment_status'] ?? 'NONE',
      totalAmount:
          double.tryParse(json['total_amount']?.toString() ?? '0.0') ?? 0.0,
      currency: json['currency'] ?? 'ETB',
      instructions: json['instructions'],
      isDelivery: json['is_delivery'] ?? false,
      items: parsedItems,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}
