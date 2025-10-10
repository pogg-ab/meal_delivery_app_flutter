// lib/models/order_item_model.dart (New File)

class OrderItemModel {
  final String id;
  final String orderId;
  final String menuItemId;
  final String name;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final String? instructions;

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.menuItemId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    this.instructions,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      menuItemId: json['menu_item_id'] ?? '',
      name: json['name'] ?? 'Unknown Item',
      unitPrice:
          double.tryParse(json['unit_price']?.toString() ?? '0.0') ?? 0.0,
      quantity: json['quantity'] ?? 0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0.0') ?? 0.0,
      instructions: json['instructions'],
    );
  }
}
