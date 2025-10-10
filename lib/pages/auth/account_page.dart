// lib/pages/auth/account_page.dart (Fully Updated with User Initial Avatar)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../models/user_model.dart';
import '../../providers/user_provider.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  // ✅ 1. ADD THE HELPER FUNCTION TO GENERATE A COLOR
  Color _getUserColor(String username) {
    // A list of pleasant, non-primary colors
    final List<Color> userColors = [
      Colors.red.shade400,
      Colors.green.shade400,
      Colors.blue.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.pink.shade400,
      Colors.indigo.shade400,
    ];

    // Use the hash code of the username to pick a consistent color
    // This ensures 'sam' always gets the same color
    final int hashCode = username.hashCode;
    final int index = hashCode.abs() % userColors.length;
    return userColors[index];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final currentUser = userProvider.currentUser;
        final isLoading = userProvider.isLoading;

        return Scaffold(
          appBar: AppBar(title: const Text("My Account")),
          body: isLoading && currentUser == null
              ? const Center(child: CircularProgressIndicator())
              : currentUser == null
              ? _buildLoggedOutView(context)
              : _buildLoggedInView(
                  context,
                  currentUser,
                ), // Pass the user model here
          bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              return CustomBottomNavigationBar(
                currentIndex: 4,
                onTap: (index) => _onItemTapped(context, index),
              );
            },
          ),
        );
      },
    );
  }

  // View for when the user is logged in
  Widget _buildLoggedInView(BuildContext context, UserModel user) {
    // ✅ 2. PREPARE THE DATA FOR THE AVATAR
    final userColor = _getUserColor(user.username);
    final initial = user.username.isNotEmpty
        ? user.username[0].toUpperCase()
        : '?';

    return ListView(
      children: [
        // Profile Section
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // ✅ 3. UPDATE THE CircleAvatar WIDGET
              CircleAvatar(
                radius: 35,
                backgroundColor: userColor, // Use the generated color
                child: Text(
                  initial, // Display the initial
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.username,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(user.email, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
        // Account options
        _buildAccountOption(
          Icons.person,
          "Profile",
          () => context.go('/profile', extra: user),
        ),
        _buildAccountOption(
          Icons.shopping_bag,
          "My Orders",
          () => context.go('/orders'),
        ),
        _buildAccountOption(Icons.payment, "Payment Methods", () {}),
        _buildAccountOption(Icons.settings, "Settings", () {}),
        _buildAccountOption(Icons.logout, "Logout", () => _logout(context)),
      ],
    );
  }

  // --- NO CHANGES BELOW THIS LINE ---

  // View for when no user is logged in
  Widget _buildLoggedOutView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("You are not logged in.", style: TextStyle(fontSize: 18)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => context.go('/login'),
            child: const Text("Go to Login"),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(BuildContext context, int index) {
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

  Future<void> _logout(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.logout();
    Fluttertoast.showToast(
      msg: "Logged out successfully.",
      backgroundColor: Colors.green,
    );
    if (context.mounted) context.go('/login');
  }

  Widget _buildAccountOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }
}
