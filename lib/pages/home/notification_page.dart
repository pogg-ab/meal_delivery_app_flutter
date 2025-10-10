import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  int _selectedIndex = 4; // Account tab stays consistent

  bool orderUpdates = true;
  bool promotions = true;
  bool recommendations = false;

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
      appBar: AppBar(
        title: const Text("Notifications"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/account'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Notification Preferences",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 12),

          SwitchListTile(
            activeColor: Colors.deepPurple,
            title: const Text("Order Updates"),
            subtitle: const Text("Get updates on your order status"),
            value: orderUpdates,
            onChanged: (value) {
              setState(() {
                orderUpdates = value;
              });
            },
            secondary: const Icon(Icons.shopping_bag, color: Colors.deepPurple),
          ),

          SwitchListTile(
            activeColor: Colors.deepPurple,
            title: const Text("Promotions"),
            subtitle: const Text("Receive special offers and discounts"),
            value: promotions,
            onChanged: (value) {
              setState(() {
                promotions = value;
              });
            },
            secondary: const Icon(Icons.local_offer, color: Colors.deepPurple),
          ),

          SwitchListTile(
            activeColor: Colors.deepPurple,
            title: const Text("Recommendations"),
            subtitle: const Text("Personalized food recommendations"),
            value: recommendations,
            onChanged: (value) {
              setState(() {
                recommendations = value;
              });
            },
            secondary: const Icon(Icons.recommend, color: Colors.deepPurple),
          ),

          const Divider(height: 32),
          const Text(
            "Recent Notifications",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 12),

          _buildNotificationItem(
            icon: Icons.shopping_bag,
            title: "Your order #1234 has been delivered",
            time: "2h ago",
          ),
          _buildNotificationItem(
            icon: Icons.local_offer,
            title: "20% off on all pizzas this weekend!",
            time: "1d ago",
          ),
          _buildNotificationItem(
            icon: Icons.recommend,
            title: "We think you’ll love trying our new sushi menu",
            time: "3d ago",
          ),
        ],
      ),
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          return CustomBottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String time,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(title),
        subtitle: Text(time, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }
}
