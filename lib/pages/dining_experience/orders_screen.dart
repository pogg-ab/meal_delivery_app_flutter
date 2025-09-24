import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/models/order.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  int _selectedIndex = 1; // Orders tab selected by default

  // Mock orders (replace with Bloc/API later)
  final List<Order> orders = [
    Order(
      items: ["Pizza", "Coke"],
      date: "2025-09-23",
      total: 12.50,
      restaurant: 'Burgeriza',
      status: 'pending',
      id: '',
      image: 'assets/images/bamsu_food.png',
    ),
    Order(
      items: ["Burger", "Fries"],
      date: "2025-09-22",
      total: 9.75,
      restaurant: '',
      status: '',
      id: '',
      image: 'assets/images/burger.png',
    ),
    Order(
      items: ["Shawarma", "Water"],
      date: "2025-09-21",
      total: 7.25,
      restaurant: 'assets/images/burger.png',
      status: '',
      id: '',
      image: '',
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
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
        context.go('/cart');
        break;
      case 4:
        context.go('/account');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Orders")),
      body: ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.items.join(', '),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(order.date),
                  const SizedBox(height: 4),
                  Text(
                    "\$${order.total.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          int cartItemCount = 0;
          if (state is CartLoaded) {
            cartItemCount = state.items.length;
          }

          return CustomBottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            // You can extend your CustomBottomNavigationBar to show a badge with cartItemCount
          );
        },
      ),
    );
  }
}
