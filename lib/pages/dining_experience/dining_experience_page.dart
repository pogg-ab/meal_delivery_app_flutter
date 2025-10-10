import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart'; // Import Bottom Nav Bar
import 'package:meal_ordering_app/core/theme.dart'; // Access theme

class DiningExperiencePage extends StatefulWidget {
  const DiningExperiencePage({super.key});

  @override
  State<DiningExperiencePage> createState() => _DiningExperiencePageState();
}

class _DiningExperiencePageState extends State<DiningExperiencePage> {
  // Set the initial selected index for the bottom navigation bar to 'Restaurants'
  int _selectedIndex = 2;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Handle navigation based on the tapped item
    switch (index) {
      case 0: // Home
        context.go('/');
        break;
      case 1: // My order
        context.go('/orders');
        break;
      case 2: // Restaurants
        context.go('/restaurants');
        break;
      case 3: // Cart
        context.go('/cart');
        break;
      case 4: // Account
        context.go('/account');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DineFlow'),
        // centerTitle: true,

        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back),
        //   onPressed: () {
        //     context.go(
        //       '/menu_item_detail',
        //     ); // or '/home', depending on your design
        //   },
        // ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              context.go('/menu_item_detail');
              print("Notification icon tapped");
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            Text(
              "Choose Your Dining",
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              "Experience",
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32.0),

            // Dine-In Card
            _buildExperienceCard(
              context: context,
              title: "Dine-In",
              description:
                  "Enjoy your meal in our comfortable restaurant setting, prepared when you're ready.",
              icon: Icons.restaurant,
              onTap: () {
                context.go('/food_preparation');
                print("Dine-In selected");
              },
            ),
            const SizedBox(height: 16.0),

            // Takeout Card
            _buildExperienceCard(
              context: context,
              title: "Takeout",
              description:
                  "Place your order ahead and pick it up fresh from our kitchen at your convenience.",
              icon: Icons.shopping_bag,
              onTap: () {
                context.go('/food_preparation');
                print("Takeout selected");
              },
            ),
            const SizedBox(height: 16.0),

            // Delivery Card
            _buildExperienceCard(
              context: context,
              title: "Delivery",
              description:
                  "Have your delicious meal brought right to your doorstep by our delivery partners.",
              icon: Icons.delivery_dining,
              onTap: () {
                context.go('/select_location');
                print("Delivery selected");
              },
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

  Widget _buildExperienceCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 60, color: colorScheme.primary),
              const SizedBox(height: 16.0),
              Text(
                title,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                description,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
