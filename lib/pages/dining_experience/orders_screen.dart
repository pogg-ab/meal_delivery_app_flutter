// lib/pages/dining_experience/orders_screen.dart (FULLY REVISED & FINAL VERSION)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:meal_ordering_app/blocs/order/order_bloc.dart';
import 'package:meal_ordering_app/blocs/order/order_event.dart';
import 'package:meal_ordering_app/blocs/order/order_state.dart';
import 'package:meal_ordering_app/models/order_model.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';
// --- NEW: Import the alerts helper we created ---
import 'package:meal_ordering_app/widgets/app_alerts.dart';

// --- REMOVED: Unnecessary imports like http, shared_preferences, etc., are gone ---

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  int _selectedIndex = 1;
  String selectedStatus = "all";
  final _logger = Logger(printer: PrettyPrinter(methodCount: 0));

  @override
  void initState() {
    super.initState();
    _logger.i("OrdersPage initState: Dispatching FetchOrders event.");
    context.read<OrderBloc>().add(FetchOrders());
  }

  // --- REMOVED: The entire local _cancelOrder function is deleted. ---
  // The BLoC now handles this logic correctly and centrally.

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        break; // Current page
      case 2:
        context.go('/restaurants');
        break;
      case 3:
        context.go('/cart');
        break;
      case 4:
        context.go('/account');
        break;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.trim().toUpperCase()) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return Colors.blue;
      case 'DELIVERED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      case 'DECLINED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Orders")),
      // --- NEW: BlocListener to handle success/error messages from the BLoC ---
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderCancellationSuccess) {
            AppAlerts.showSuccessToast('Order successfully cancelled!');
            // The BLoC automatically re-fetches the orders, so no extra action is needed here.
          } else if (state is OrderCancellationFailure) {
            AppAlerts.showErrorToast('Error: ${state.message}');
          }
        },
        child: Column(
          children: [
            // Filter Tabs
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                children: [
                  _buildFilterChip("all", "All"),
                  _buildFilterChip("PENDING", "Pending"),
                  _buildFilterChip("DELIVERED", "Delivered"),
                  _buildFilterChip("CANCELLED", "Canceled"),
                ],
              ),
            ),
            const Divider(height: 1),

            // Orders List
            Expanded(
              child: BlocBuilder<OrderBloc, OrderState>(
                builder: (context, state) {
                  // This condition prevents the loading spinner from flashing during a refresh
                  if (state is OrdersLoading && state is! OrdersLoaded) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is OrdersError) {
                    return Center(child: Text('Error: ${state.message}'));
                  }
                  if (state is OrdersLoaded) {
                    final filteredOrders = selectedStatus == "all"
                        ? state.orders
                        : state.orders.where((order) => order.status.trim().toUpperCase() == selectedStatus.toUpperCase()).toList();

                    if (filteredOrders.isEmpty) {
                      return const Center(child: Text("No orders found for this status."));
                    }

                    return ListView.builder(
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];
                        return _buildOrderCard(context, order);
                      },
                    );
                  }
                  return const Center(child: Text("You have no orders yet."));
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final statusColor = _getStatusColor(order.status);
    final itemsTitle = order.items.map((item) => item.name).take(2).join(', ');

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: InkWell(
        onTap: () => context.go('/order_detail', extra: order),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Order #${order.id.substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("${order.currency} ${order.totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
                ],
              ),
              const SizedBox(height: 8),
              Text(itemsTitle, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              Text(DateFormat('MMMM d, yyyy - hh:mm a').format(order.createdAt), style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: Text(order.status.trim().toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  if (order.status.trim().toUpperCase() == 'PENDING') ...[
                    const Spacer(),
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap, visualDensity: VisualDensity.compact),
                      child: const Text("Cancel", style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        // Using the AppAlerts helper for a consistent confirmation dialog
                        AppAlerts.showConfirmationDialog(
                          context: context,
                          title: 'Confirm Cancellation',
                          content: 'Are you sure you want to cancel this order?',
                          confirmText: 'Yes, Cancel',
                          onConfirm: () {
                            // --- THIS IS THE CORE FIX ---
                            // We now dispatch an event to the BLoC instead of calling the old local function.
                            context.read<OrderBloc>().add(CancelOrder(order.id));
                          },
                        );
                      },
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = selectedStatus == value;
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => selectedStatus = value),
        selectedColor: primaryColor.withOpacity(0.2),
        labelStyle: TextStyle(
          color: isSelected ? primaryColor : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: isSelected ? primaryColor : Colors.grey.shade300),
      ),
    );
  }
}