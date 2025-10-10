// lib/pages/dining_experience/cart_page.dart (Fully Corrected & Final)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/models/cart_item.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int _selectedIndex = 3;
  final _instructionsController = TextEditingController();
  bool _isDelivery = true;

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/orders');
        break;
      case 2:
        context.go('/restaurants');
        break;
      case 3:
        break;
      case 4:
        context.go('/account');
        break;
    }
  }

  void _showClearCartDialog(BuildContext context, String newRestaurantName) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Start New Order?"),
        content: Text(
          "Your cart has items from another restaurant. Clear it to add items from $newRestaurantName?",
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          FilledButton(
            child: const Text("Clear Cart"),
            onPressed: () {
              context.read<CartBloc>().add(ClearCart());
              Navigator.of(dialogContext).pop();
              Fluttertoast.showToast(msg: "Cart cleared.");
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Cart")),
      body: BlocListener<CartBloc, CartState>(
        listener: (context, state) {
          if (state is CartLoaded && state.showClearCartDialog) {
            _showClearCartDialog(
              context,
              state.newRestaurantName ?? 'this restaurant',
            );
          }
          if (state is OrderPlacementSuccess) {
            Fluttertoast.showToast(
              msg: "Order placed successfully!",
              backgroundColor: Colors.green,
            );
            context.read<CartBloc>().add(ClearCart());
            context.go(
              '/delivery_tracking',
              extra: state.orderConfirmation['id'],
            );
          }
          if (state is OrderPlacementFailure) {
            Fluttertoast.showToast(
              msg: "Order failed: ${state.error}",
              backgroundColor: Colors.red,
            );
          }
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state is CartLoaded && state.items.isNotEmpty) {
              final cartItems = state.items;
              final totalAmount = state.totalAmount;
              const deliveryFee = 50.00;

              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) =>
                          _buildCartItemCard(context, cartItems[index]),
                    ),
                    const Divider(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Order Options",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _instructionsController,
                            decoration: const InputDecoration(
                              labelText: 'General Instructions',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 2,
                          ),
                          SwitchListTile(
                            title: const Text('Delivery'),
                            subtitle: const Text('Toggle for Pickup'),
                            value: _isDelivery,
                            onChanged: (value) =>
                                setState(() => _isDelivery = value),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 16),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildSummaryRow("Subtotal", totalAmount),
                          if (_isDelivery) ...[
                            const SizedBox(height: 8),
                            _buildSummaryRow("Delivery fee", deliveryFee),
                          ],
                          const Divider(height: 24),
                          _buildSummaryRow(
                            "Total",
                            totalAmount + (_isDelivery ? deliveryFee : 0),
                            isTotal: true,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: state is OrderPlacementInProgress
                                  ? null
                                  : () {
                                      context.read<CartBloc>().add(
                                        PlaceOrder(
                                          isDelivery: _isDelivery,
                                          instructions: _instructionsController
                                              .text
                                              .trim(),
                                        ),
                                      );
                                    },
                              child: state is OrderPlacementInProgress
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      "Place Order",
                                      style: TextStyle(fontSize: 18),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            return _buildEmptyCartView(context);
          },
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  // ✅ --- HELPER WIDGETS ARE NOW FULLY IMPLEMENTED ---

  Widget _buildEmptyCartView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            "Your cart is empty",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Add items from a restaurant to get started.",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => context.go('/restaurants'),
            child: const Text("Browse Restaurants"),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(BuildContext context, CartItem item) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.asset(
                item.menuItem.imageUrl ?? 'assets/images/default_food.png',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 70,
                  height: 70,
                  color: Colors.grey[200],
                  child: const Icon(Icons.restaurant, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.menuItem.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (item.specialInstructions != null &&
                      item.specialInstructions!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '"${item.specialInstructions!}"',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    "ETB ${item.totalPrice.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    if (item.quantity > 1) {
                      context.read<CartBloc>().add(
                        UpdateItemQuantity(
                          cartItemId: item.id,
                          newQuantity: item.quantity - 1,
                        ),
                      );
                    } else {
                      context.read<CartBloc>().add(RemoveFromCart(item));
                    }
                  },
                ),
                Text(
                  item.quantity.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.green,
                  ),
                  onPressed: () => context.read<CartBloc>().add(
                    UpdateItemQuantity(
                      cartItemId: item.id,
                      newQuantity: item.quantity + 1,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    final style = TextStyle(
      fontSize: isTotal ? 18 : 16,
      fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          "ETB ${amount.toStringAsFixed(2)}",
          style: style.copyWith(color: isTotal ? Colors.green : null),
        ),
      ],
    );
  }
}
