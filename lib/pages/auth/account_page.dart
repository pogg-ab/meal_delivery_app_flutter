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

  // This helper function is excellent, no changes needed here.
  Color _getUserColor(String username) {
    final List<Color> userColors = [
      Colors.red.shade400, Colors.green.shade400, Colors.blue.shade400,
      Colors.orange.shade400, Colors.purple.shade400, Colors.teal.shade400,
      Colors.pink.shade400, Colors.indigo.shade400,
    ];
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
          // Let the theme handle the AppBar style
          appBar: AppBar(title: const Text("My Account")),
          body: isLoading && currentUser == null
              ? const Center(child: CircularProgressIndicator())
              : currentUser == null
                  ? _buildLoggedOutView(context)
                  : _buildLoggedInView(context, currentUser),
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

  // ✅ REDESIGNED: The main view for a logged-in user, now organized into cards.
  Widget _buildLoggedInView(BuildContext context, UserModel user) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildProfileHeader(context, user),
            const SizedBox(height: 24),
            _buildOptionsCard(context, user),
            const SizedBox(height: 24),
            _buildLogoutButton(context),
          ],
        ),
      ),
    );
  }

  // --- NEW, BEAUTIFUL HELPER WIDGETS ---

  Widget _buildProfileHeader(BuildContext context, UserModel user) {
    final userColor = _getUserColor(user.username);
    final initial = user.username.isNotEmpty ? user.username[0].toUpperCase() : '?';

    // A beautiful card to highlight the user's profile information.
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: userColor,
              child: Text(
                initial,
                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.username,
                    // Use the theme's text styles for consistency
                    style: Theme.of(context).textTheme.headlineSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionsCard(BuildContext context, UserModel user) {
    // A card to group all the navigation options together.
    return Card(
      child: Column(
        children: [
          _buildAccountOption(Icons.person_outline, "Profile", () => context.go('/profile', extra: user)),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _buildAccountOption(Icons.shopping_bag_outlined, "My Orders", () => context.go('/orders')),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _buildAccountOption(Icons.payment_outlined, "Payment Methods", () {}),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _buildAccountOption(Icons.settings_outlined, "Settings", () {}),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    // A distinct button for the logout action, making it clear and easy to tap.
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.logout),
        label: const Text("Logout"),
        onPressed: () => _logout(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // ✅ ENHANCED: A more engaging view for logged-out users.
  Widget _buildLoggedOutView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off_outlined, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            Text(
              "Access Your Account",
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              "Log in to view your orders, manage your profile, and enjoy a seamless checkout experience.",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text("Go to Login"),
              onPressed: () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIC METHODS (Unchanged but verified to work) ---

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0: context.go('/'); break;
      case 1: context.go('/orders'); break;
      case 2: context.go('/restaurants'); break;
      case 3: context.go('/cart'); break;
      case 4: context.go('/account'); break;
    }
  }

  Future<void> _logout(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.logout();
    Fluttertoast.showToast(msg: "Logged out successfully.", backgroundColor: Colors.green);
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
