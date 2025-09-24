import 'package:flutter/material.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final int cartItemCount; // Added parameter to receive cart item count

  const CustomBottomNavigationBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    this.cartItemCount = 0, // Default to 0 if not provided
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: [
        const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        const BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'My order',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.restaurant_menu),
          label: 'Restaurants',
        ),
        BottomNavigationBarItem(
          icon: Stack(
            // Use Stack to overlay the badge on the cart icon
            children: [
              const Icon(Icons.shopping_cart), // The cart icon
              if (cartItemCount > 0) // Conditionally display the badge
                Positioned(
                  right: 0, // Position badge to the top-right of the icon
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(
                      2,
                    ), // Small padding for the badge content
                    decoration: BoxDecoration(
                      color: Colors.red, // Red background for the badge
                      borderRadius: BorderRadius.circular(
                        6,
                      ), // Rounded corners for the badge
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 12, // Minimum width for the badge
                      minHeight: 12, // Minimum height for the badge
                    ),
                    child: Text(
                      cartItemCount.toString(), // Display the item count
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8, // Small font size for the count
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          label: 'Cart',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Account',
        ),
      ],
    );
  }
}
