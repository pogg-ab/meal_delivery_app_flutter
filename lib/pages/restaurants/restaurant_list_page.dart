import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_state.dart';
import 'package:meal_ordering_app/models/restaurant.dart';
import 'package:meal_ordering_app/core/theme.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';
// import 'package:meal_ordering_app/widgets/common/bottom_nav_bar.dart'; // Import Bottom Nav Bar

class RestaurantListPage extends StatefulWidget {
  const RestaurantListPage({Key? key}) : super(key: key);

  @override
  State<RestaurantListPage> createState() => _RestaurantListPageState();
}

class _RestaurantListPageState extends State<RestaurantListPage> {
  // Set the initial selected index for the bottom navigation bar to 'Restaurants'
  int _selectedIndex =
      2; // Home=0, My order=1, Restaurants=2, Cart=3, Account=4

  @override
  void initState() {
    super.initState();
    // Ensure restaurants are loaded if not already, or if navigating directly here.
    // If navigating from HomePage, the bloc might already have data.
    // It's often good practice to ensure data is loaded if this page is accessed independently.
    // context.read<RestaurantBloc>().add(LoadRestaurants()); // Uncomment if needed
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Use GoRouter for navigation
    switch (index) {
      case 0:
        context.go('/'); // Go to Home
        break;
      case 1:
        context.go('/orders'); // Example: Navigate to Orders Page
        break;
      case 2: // Restaurants Tab is already selected, no navigation needed unless switching from another page
        // If you were on a different tab and came to Restaurants, this would navigate.
        // For now, we are already on Restaurants.
        break;
      case 3:
        context.go('/cart'); // Example: Navigate to Cart Page
        break;
      case 4:
        context.go('/account'); // Example: Navigate to Account Page
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurants'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'), // Navigate back to home
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Displaying the list of restaurants based on Bloc state
          Expanded(
            child: BlocBuilder<RestaurantBloc, RestaurantState>(
              builder: (context, state) {
                if (state is RestaurantLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is RestaurantLoaded) {
                  if (state.restaurants.isEmpty) {
                    return const Center(
                      child: Text(
                        'No restaurants found matching your criteria.',
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: state?.restaurants.length,
                    itemBuilder: (context, index) {
                      final restaurant = state.restaurants[index];
                      return _buildRestaurantListItem(
                        restaurant,
                        context,
                        textTheme,
                        colorScheme,
                      );
                    },
                  );
                } else if (state is RestaurantError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return Container(); // Initial or empty state
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex, // Pass the selected index
        onTap: _onItemTapped, // Pass the handler for item taps
      ),
    );
  }

  // Helper widget for each restaurant item in the list
  Widget _buildRestaurantListItem(
    Restaurant restaurant,
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: InkWell(
        onTap: () {
          // Navigate to Restaurant Detail Page, passing the restaurant object via 'extra'
          context.go(
            '/restaurantsdetail',
            extra: restaurant,
          ); // <-- Changed path to '/restaurantsdetail'
          print("Tapped on ${restaurant.name}");
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Restaurant Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.asset(
                  restaurant.imageUrl,
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12.0),
              // Restaurant Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    // Rating and Delivery Time
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4.0),
                        Text(
                          restaurant.rating.toString(),
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(width: 12.0),
                        Icon(
                          Icons.delivery_dining,
                          color: Colors.grey,
                          size: 16,
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          "${restaurant.deliveryTime} mins",
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    // Cuisine Type
                    Text(
                      restaurant.cuisine,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Deal if available
                    if (restaurant.deal.isNotEmpty) ...[
                      const SizedBox(height: 4.0),
                      Text(
                        restaurant.deal,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
