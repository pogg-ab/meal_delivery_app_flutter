// lib/pages/home/home_page.dart (Fully Restored & Updated)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_event.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_state.dart';
import 'package:meal_ordering_app/models/restaurant.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';
import 'package:meal_ordering_app/widgets/filter_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final _logger = Logger(printer: PrettyPrinter(methodCount: 1));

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
    setState(() => _selectedIndex = index);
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
    _logger.i("HomePage initState: Triggering initial restaurant load.");
    context.read<RestaurantBloc>().add(LoadRestaurants(isRefreshing: true));
  }

  @override
  Widget build(BuildContext context) {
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
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const FilterPage(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () => context.go('/notifications'),
          ),
        ],
      ),
      body: BlocBuilder<RestaurantBloc, RestaurantState>(
        builder: (context, state) {
          List<Restaurant> restaurants = (state is RestaurantLoaded)
              ? state.restaurants
              : [];

          if (state is RestaurantLoading && restaurants.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is RestaurantError) {
            _logger.e(
              "HomePage BlocBuilder received error state: ${state.message}",
            );
            return Center(child: Text(state.message));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: "Search restaurants or foods",
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      _logger.d(
                        "Search query changed: '$value'. Triggering search.",
                      );
                      context.read<RestaurantBloc>().add(
                        LoadRestaurants(query: value, isRefreshing: true),
                      );
                    },
                  ),
                ),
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
                      itemBuilder: (context, index) => _buildCategoryItem(
                        context: context,
                        category: _categories[index],
                      ),
                    ),
                  ),
                ),
                _buildSectionHeader(
                  title: "Recommended for you",
                  onSeeAllPressed: () => context.go('/restaurants'),
                ),
                _buildRestaurantHorizontalList(
                  restaurants.take(5).toList(),
                  context,
                ),
                const SizedBox(height: 20.0),
                _buildSectionHeader(
                  title: "Sale up to 50%",
                  onSeeAllPressed: () => context.go('/restaurants'),
                ),
                _buildRestaurantHorizontalList(
                  restaurants.skip(5).take(5).toList(),
                  context,
                ),
                const SizedBox(height: 20.0),
                _buildSectionHeader(
                  title: "Restaurants",
                  onSeeAllPressed: () => context.go('/restaurants'),
                ),
                if (restaurants.isEmpty && state is! RestaurantLoading)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: Text("No restaurants found.")),
                  ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: restaurants.length,
                  itemBuilder: (context, index) => _buildRestaurantCard(
                    restaurants[index],
                    context,
                    isHorizontal: false,
                  ),
                ),
                const SizedBox(height: 80.0),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          int cartItemCount = (state is CartLoaded) ? state.items.length : 0;
          return CustomBottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
          );
        },
      ),
    );
  }

  // --- Helper Methods (Restored and Unchanged) ---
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
        _logger.d(
          "Category tapped: '${category['label']}'. Triggering search.",
        );
        context.read<RestaurantBloc>().add(
          LoadRestaurants(query: category['label'], isRefreshing: true),
        );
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
    if (restaurants.isEmpty)
      return const SizedBox(
        height: 220,
        child: Center(child: Text("No restaurants to show in this section.")),
      );
    return SizedBox(
      height: 220.0,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: restaurants.length,
        itemBuilder: (context, index) => _buildRestaurantCard(
          restaurants[index],
          context,
          isHorizontal: true,
        ),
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
        onTap: () => context.go('/restaurantsdetail', extra: restaurant),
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
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: isHorizontal ? 120 : 160,
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.restaurant_menu,
                      color: Colors.grey,
                    ),
                  ),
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
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4.0),
                        Text(
                          restaurant.rating.toString(),
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(width: 12.0),
                        const Icon(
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
    );
  }
}
