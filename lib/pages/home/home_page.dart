import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Assuming you are using flutter_bloc
import 'package:go_router/go_router.dart'; // For navigation
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_bloc.dart'; // Example Bloc
import 'package:meal_ordering_app/models/restaurant.dart'; // Your Restaurant model
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart'; // Your Bottom Nav Bar
import 'package:meal_ordering_app/core/theme.dart'; // Access theme
import 'package:meal_ordering_app/widgets/filter_page.dart'; // Import FilterPage

// --- Mock Restaurant Model (Create lib/models/restaurant.dart if not done) ---
// class Restaurant { ... } // Ensure this is correctly defined in lib/models/restaurant.dart
// --- End Mock Restaurant Model ---

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0; // For bottom navigation

  // Mock data for categories (use paths like images/...)
  final List<Map<String, dynamic>> _categories = const [
    {'icon': 'assets/icons/rice.png', 'label': 'Rice'},
    {'icon': 'assets/icons/healthy.png', 'label': 'Healthy'},
    {'icon': 'assets/icons/drink.png', 'label': 'Drink'},
    {'icon': 'assets/icons/fastfood.png', 'label': 'Fastfood'},
    {'icon': 'assets/icons/snacks.png', 'label': 'Snacks'},
    {'icon': 'assets/icons/noodles.png', 'label': 'Noodles'},
    {'icon': 'assets/icons/burger.png', 'label': 'Burger'},
    {'icon': 'assets/icons/pizza.png', 'label': 'Pizza'},
    {'icon': 'assets/icons/traditional.png', 'label': 'Traditional'},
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
  void initState() {
    super.initState();
    // Dispatch event to load restaurants when the page initializes
    context.read<RestaurantBloc>().add(LoadRestaurants());
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        leading: IconButton(
          icon: const Icon(Icons.location_on_outlined),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.0),
                  ),
                ),
                builder: (BuildContext context) {
                  return FilterPage();
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      // Wrap the main content Column with SingleChildScrollView
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar with Map Icon
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search restaurants or foods",
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.grey,
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: IconButton(
                            icon: const Icon(
                              Icons.map_outlined,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              print("Map search icon pressed");
                            },
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        context.read<RestaurantBloc>().add(
                          SearchRestaurants(query: value),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Category Filters
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return _buildCategoryItem(
                      context: context,
                      category: category,
                    );
                  },
                ),
              ),
            ),

            // Recommended for you Section
            _buildSectionHeader(
              title: "Recommended for you",
              onSeeAllPressed: () {
                print("See All Recommended tapped");
                // TODO: Navigate to a screen showing all recommended restaurants
                context.go('/restaurants');
              },
            ),
            _buildRestaurantHorizontalList(
              _mockRecommendedRestaurants,
              context,
            ),
            const SizedBox(height: 20.0),

            // Sale up to 50% Section
            _buildSectionHeader(
              title: "Sale up to 50%",
              onSeeAllPressed: () {
                print("See All Sale tapped");
                // TODO: Navigate to a screen showing all sale restaurants
                context.go('/restaurants');
              },
            ),
            _buildRestaurantHorizontalList(_mockSaleRestaurants, context),
            const SizedBox(height: 20.0),

            // Restaurants Section (Vertical List)
            _buildSectionHeader(
              title: "Restaurants",
              onSeeAllPressed: () {
                print("See All Restaurants tapped");
                // context.go('/restaurants'); // Example navigation
                context.go('/restaurants');
              },
            ),
            ListView.builder(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(), // Disable scroll on this ListView as the parent SingleChildScrollView handles it
              itemCount: _mockAllRestaurants.length,
              itemBuilder: (context, index) {
                return _buildRestaurantCard(
                  _mockAllRestaurants[index],
                  context,
                  isHorizontal: false,
                );
              },
            ),
            const SizedBox(height: 80.0), // Space for the bottom nav bar
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          int cartItemCount = 0;
          if (state is CartLoaded) {
            cartItemCount =
                state.items.length; // Get the number of items in the cart
          }

          return CustomBottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            // You'll need to add a way to display the cart count in your CustomBottomNavigationBar widget
            // For example, by passing cartItemCount and having the widget display a badge.
            // If CustomBottomNavigationBar doesn't support it yet, you'll need to modify it.
          );
        },
      ),
    );
  }

  // --- Helper Methods for UI Components ---

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onSeeAllPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          TextButton(
            onPressed: onSeeAllPressed,
            child: Text(
              "See All",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem({
    required BuildContext context,
    required Map<String, dynamic> category,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        // Dispatch a filter event to the RestaurantBloc
        context.read<RestaurantBloc>().add(
          ApplyFilters(cuisine: category['label']),
        );
        print("Tapped on category: ${category['label']}");
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Image.asset(category['icon'], fit: BoxFit.contain),
            ),
            const SizedBox(height: 8.0),
            Text(category['label'], style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantHorizontalList(
    List<Restaurant> restaurants,
    BuildContext context,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: 220.0,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          return _buildRestaurantCard(
            restaurants[index],
            context,
            isHorizontal: true,
          );
        },
      ),
    );
  }

  Widget _buildRestaurantCard(
    Restaurant restaurant,
    BuildContext context, {
    bool isHorizontal = true,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final cardWidth = isHorizontal ? 200.0 : double.infinity;

    return Card(
      margin: isHorizontal
          ? const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0)
          : const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: InkWell(
        onTap: () {
          // Navigate to Restaurant Detail Page, passing the restaurant object via 'extra'
          context.go('/restaurantsdetail', extra: restaurant); // Corrected path
          print("Tapped on ${restaurant.name}");
        },
        child: SizedBox(
          width: cardWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12.0),
                ),
                child: Image.asset(
                  restaurant.imageUrl,
                  height: isHorizontal ? 120 : 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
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
                    const SizedBox(height: 5.0),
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
                    if (restaurant.deal.isNotEmpty) ...[
                      const SizedBox(height: 6.0),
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
      // ... inside HomePage's _buildRestaurantCard ...
      // child: InkWell(
      //   onTap: () {
      //     // Navigate to Restaurant Detail Page, passing the restaurant object via 'extra'
      //     context.go(
      //       '/restaurantsdetail',
      //       extra: restaurant,
      //     ); // Correctly passing the restaurant object
      //     print("Tapped on ${restaurant.name}");
      //   },
      //   // ... rest of the widget ...
      // ),
      // ...
    );
  }

  // --- Mock Data (Replace with Bloc data eventually) ---
  // Ensure you have placeholder images in your assets/images/ folder
  // and icons in assets/icons/
  final List<Restaurant> _mockRecommendedRestaurants = [
    Restaurant(
      id: "r1",
      name: "Bamsu Restaurant",
      imageUrl: "assets/images/bamsu_food.png",
      rating: 4.1,
      deliveryTime: 20,
      cuisine: "Sandwich",
    ),
    Restaurant(
      id: "r2",
      name: "B Fresh Coffee",
      imageUrl: "assets/images/fresh_coffee.png",
      rating: 4.5,
      deliveryTime: 30,
      cuisine: "Coffee",
    ),
    Restaurant(
      id: "r3",
      name: "Loran Seafood",
      imageUrl: "assets/images/seafood_dish.png",
      rating: 4.2,
      deliveryTime: 30,
      cuisine: "Seafood",
    ),
  ];

  final List<Restaurant> _mockSaleRestaurants = [
    Restaurant(
      id: "r4",
      name: "Laura Green",
      imageUrl: "assets/images/green_salad.png",
      rating: 4.7,
      deliveryTime: 30,
      cuisine: "Healthy",
      deal: "Sale up to 50%",
    ),
    Restaurant(
      id: "r5",
      name: "Little Milk",
      imageUrl: "assets/images/milk_bottle.png",
      rating: 4.8,
      deliveryTime: 15,
      cuisine: "Drinks",
      deal: "Sale up to 50%",
    ),
    Restaurant(
      id: "r6",
      name: "Pasta E'molze",
      imageUrl: "assets/images/pasta.png",
      rating: 4.7,
      deliveryTime: 30,
      cuisine: "Italian",
      deal: "Sale up to 50%",
    ),
  ];

  final List<Restaurant> _mockAllRestaurants = [
    Restaurant(
      id: "r7",
      name: "Boss Burger (summit)",
      imageUrl: "assets/images/burger.png",
      rating: 4.2,
      deliveryTime: 2,
      cuisine: "Fastfood",
      deal: "Fasting burgers discount",
    ),
    Restaurant(
      id: "r8",
      name: "Bamsu Restaurant",
      imageUrl: "assets/images/bamsu_food.png",
      rating: 3.0,
      deliveryTime: 2.5,
      cuisine: "Chicken Salad & Sandwich",
    ),
    Restaurant(
      id: "r9",
      name: "Spicy Noodle House",
      imageUrl: "assets/images/burger.png",
      rating: 4.0,
      deliveryTime: 25,
      cuisine: "Noodles",
    ),
    Restaurant(
      id: "r10",
      name: "Burger Joint",
      imageUrl: "assets/images/burger.png",
      rating: 4.3,
      deliveryTime: 22,
      cuisine: "Burger",
    ),
    Restaurant(
      id: "r11",
      name: "Pizza Palace",
      imageUrl: "assets/images/bamsu_food.png",
      rating: 4.6,
      deliveryTime: 28,
      cuisine: "Pizza",
    ),
    Restaurant(
      id: "r12",
      name: "Traditional Eats",
      imageUrl: "assets/images/traditional.png",
      rating: 4.4,
      deliveryTime: 35,
      cuisine: "Traditional",
    ),
  ];
  // --- End Mock Data ---
}
