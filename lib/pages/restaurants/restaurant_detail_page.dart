import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/models/menu_item.dart';
import 'package:meal_ordering_app/models/restaurant.dart'; // Your Restaurant model
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';
// import 'package:meal_ordering_app/widgets/common/bottom_nav_bar.dart'; // Your Bottom Nav Bar
import 'package:meal_ordering_app/core/theme.dart'; // Access theme
// import 'package:meal_ordering_app/widgets/menu/menu_item_detail_sheet.dart';
import 'package:meal_ordering_app/widgets/menu_item_detail_sheet.dart'; // Import the new widget

// Assume you have a model for menu items as well, defined in lib/models/menu_item.dart
// If not, include it here or ensure it's imported.
// class MenuItem { ... }
// class OptionGroup { ... }
// class OptionItem { ... }

class RestaurantDetailPage extends StatefulWidget {
  final Restaurant restaurant;

  const RestaurantDetailPage({Key? key, required this.restaurant})
    : super(key: key);

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  int _selectedIndex = 2; // Restaurants tab is selected

  // Mock menu items for the restaurant
  final List<MenuItem> _menuItems = [
    MenuItem(
      id: 'm1',
      name: 'Fried Chicken',
      description: 'Crispy and juicy fried chicken pieces.',
      price: 15.00,
      basePrice: 100,
      imageUrl: 'assets/images/bamsu_food.png', // Replace with actual asset
      availability: true,
      optionGroups: [
        OptionGroup(
          name: 'Size',
          options: [
            OptionItem(name: 'S', price: 0.0, isDefault: false),
            OptionItem(name: 'M', price: 5.0, isDefault: false),
            OptionItem(
              name: 'L',
              price: 10.0,
              isDefault: true,
            ), // Default to Large
          ],
        ),
        OptionGroup(
          name: 'Topping',
          options: [
            OptionItem(name: 'Corn', price: 2.0, isDefault: true),
            OptionItem(name: 'Cheese Cheddar', price: 5.0, isDefault: true),
            OptionItem(name: 'Salted egg', price: 10.0, isDefault: false),
          ],
        ),
        OptionGroup(
          name: 'Spiciness',
          options: [
            OptionItem(name: 'No', price: 0.0, isDefault: false),
            OptionItem(
              name: 'Hot',
              price: 0.0,
              // basePrice: 10,
              isDefault: true,
            ), // Default to Hot
            OptionItem(name: 'Very hot', price: 0.0, isDefault: false),
          ],
        ),
      ],
    ),
    MenuItem(
      id: 'm2',
      name: 'Chicken Salad',
      description: 'Fresh salad with grilled chicken breast.',
      basePrice: 15.00,
      price: 100,
      imageUrl: 'assets/images/noodles.png',
      availability: true,
      optionGroups: [
        OptionGroup(
          name: 'Size',
          options: [
            OptionItem(name: 'Small', price: 0.0, isDefault: true),
            OptionItem(name: 'Medium', price: 3.0, isDefault: false),
            OptionItem(name: 'Large', price: 6.0, isDefault: false),
          ],
        ),
        OptionGroup(
          name: 'Dressing',
          options: [
            OptionItem(name: 'Ranch', price: 0.0, isDefault: true),
            OptionItem(name: 'Balsamic', price: 1.0, isDefault: false),
            OptionItem(name: 'Caesar', price: 1.0, isDefault: false),
          ],
        ),
      ],
    ),
    // Add more mock menu items with their option groups as needed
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
        break; // Already on Restaurants tab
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
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.restaurant.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
      ),
      body: Column(
        children: [
          _buildRestaurantHeader(context, textTheme, colorScheme),
          const SizedBox(height: 16.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              "Menu",
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          Expanded(
            child: ListView.builder(
              itemCount: _menuItems.length,
              itemBuilder: (context, index) {
                return _buildMenuItem(
                  _menuItems[index],
                  context,
                  textTheme,
                  colorScheme,
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildRestaurantHeader(
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Stack(
      children: [
        ClipRRect(
          child: Image.asset(
            widget.restaurant.imageUrl,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.restaurant.name,
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoRow(
                      Icons.access_time,
                      "6am - 9pm",
                      Colors.white70,
                    ), // Dynamic data needed
                    _buildInfoRow(
                      Icons.location_on_outlined,
                      "${widget.restaurant.deliveryTime} km",
                      Colors.white70,
                    ), // Using deliveryTime as proxy
                    _buildInfoRow(
                      Icons.attach_money,
                      "\$5 - \$50",
                      Colors.white70,
                    ), // Dynamic data needed
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    if (widget.restaurant.deal.isNotEmpty)
                      _buildBadge(
                        text: widget.restaurant.deal,
                        color: Colors.green.withOpacity(0.8),
                        textColor: Colors.white,
                      ),
                    const SizedBox(width: 8.0),
                    _buildBadge(
                      text: "Near you",
                      color: Colors.white.withOpacity(0.3),
                      textColor: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 4.0),
        Text(text, style: TextStyle(color: color, fontSize: 12.0)),
      ],
    );
  }

  Widget _buildBadge({
    required String text,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 12.0,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    MenuItem item,
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Image.asset(
              item.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 80,
                height: 80,
                color: Colors.grey.shade300,
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        item.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!item.availability)
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          "Unavailable",
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4.0),
                Text(
                  item.description,
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "\$${item.basePrice.toStringAsFixed(2)}", // Format price
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: item.availability
                          ? () {
                              // Show the bottom sheet when "Add" is tapped
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20.0),
                                  ),
                                ),
                                builder: (BuildContext sheetContext) {
                                  // Pass the necessary data to the modal
                                  return MenuItemDetailSheet(
                                    menuItem: item,
                                    restaurant: widget.restaurant,
                                  );
                                },
                              );
                            }
                          : null, // Disable button if item is unavailable
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: Text(
                        "Add",
                        style: textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
