import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For date formatting

// Placeholder Order model
class OrderItem {
  final String name;
  final int quantity;
  final double price;

  OrderItem({required this.name, required this.quantity, required this.price});
}

class Order {
  final String id;
  final String orderNumber;
  final DateTime orderDate;
  final String status;
  String fulfillmentMethod; // Mutable for demonstration
  final String deliveryAddress;
  final double totalAmount;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderNumber,
    required this.orderDate,
    required this.status,
    required this.fulfillmentMethod,
    required this.deliveryAddress,
    required this.totalAmount,
    required this.items,
  });
}

class OrderDetailScreen extends StatefulWidget {
  final Order? order;

  const OrderDetailScreen({super.key, this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final Order _dummyOrder = Order(
    id: 'dummy_order_id',
    orderNumber: 'N/A',
    orderDate: DateTime(2025, 9, 25, 11, 42),
    status: 'No Order Data',
    fulfillmentMethod: 'Takeaway',
    deliveryAddress: 'No address available',
    totalAmount: 0.00,
    items: [OrderItem(name: 'No item data', quantity: 0, price: 0.00)],
  );

  void _handleChangeFulfillment(String newMethod) {
    setState(() {
      if (widget.order != null) {
        widget.order!.fulfillmentMethod = newMethod;
      } else {
        _dummyOrder.fulfillmentMethod = newMethod;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Fulfillment changed to $newMethod')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = widget.order ?? _dummyOrder;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text("Order Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Order Summary ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Order #${order.orderNumber}",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: order.orderNumber == 'N/A' ? Colors.grey : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Placed on: ${DateFormat('yyyy-MM-dd, hh:mm a').format(order.orderDate)}",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (order.status != 'No Order Data')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status, theme),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.status,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            const Divider(height: 32),

            // --- Fulfillment Method ---
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Fulfillment Method",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      _getFulfillmentIcon(order.fulfillmentMethod),
                      color: theme.primaryColor,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      order.fulfillmentMethod,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () => _showFulfillmentOptions(context),
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text("Change"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 32),

            // --- Delivery Address ---
            if (order.fulfillmentMethod == "Delivery" &&
                order.deliveryAddress.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Delivery Address",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: theme.primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          order.deliveryAddress,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            if (order.fulfillmentMethod == "Delivery" &&
                order.deliveryAddress.isNotEmpty)
              const Divider(height: 32),

            // --- Items ---
            Text(
              "Items (${order.items.length})",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (order.items.isEmpty ||
                (order.items.length == 1 && order.items[0].quantity == 0))
              Text(
                "No item data available.",
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.items.length,
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            "${item.name} x${item.quantity}",
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            "\$${(item.price * item.quantity).toStringAsFixed(2)}",
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const Divider(height: 32),

            // --- Total ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total Amount",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "\$${order.totalAmount.toStringAsFixed(2)}",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- Action Buttons ---
            if (order.status == "Out for Delivery")
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => print("Track Driver tapped"),
                  icon: const Icon(Icons.delivery_dining),
                  label: const Text("Track Driver"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )
            else if (order.status == "Delivered")
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => print("Order confirmed/rated"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Confirm Receipt / Rate Order"),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'processing':
        return Colors.orange;
      case 'out for delivery':
        return Colors.blue;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'no order data':
        return Colors.grey;
      default:
        return theme.primaryColor;
    }
  }

  IconData _getFulfillmentIcon(String method) {
    switch (method) {
      case "Takeaway":
        return Icons.shopping_bag;
      case "Delivery":
        return Icons.delivery_dining;
      default:
        return Icons.help_outline;
    }
  }

  void _showFulfillmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text('Takeaway'),
              onTap: () {
                _handleChangeFulfillment("Takeaway");
                Navigator.of(bc).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delivery_dining),
              title: const Text('Delivery'),
              onTap: () {
                _handleChangeFulfillment("Delivery");
                Navigator.of(bc).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
