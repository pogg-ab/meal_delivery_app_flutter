// lib/pages/restaurants/restaurant_list_page.dart (Truly Final & Corrected)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_event.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_state.dart';
import 'package:meal_ordering_app/models/restaurant.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';

class RestaurantListPage extends StatefulWidget {
  const RestaurantListPage({Key? key}) : super(key: key);

  @override
  State<RestaurantListPage> createState() => _RestaurantListPageState();
}

class _RestaurantListPageState extends State<RestaurantListPage> {
  final _scrollController = ScrollController();
  final _logger = Logger(
    printer: PrettyPrinter(methodCount: 1, printTime: false),
  );
  int _selectedIndex = 2;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    _logger.i(
      "RestaurantListPage initState: Checking if initial load is needed.",
    );
    final currentState = context.read<RestaurantBloc>().state;
    if (currentState is! RestaurantLoaded || currentState.restaurants.isEmpty) {
      _logger.i(
        "State is not loaded or is empty. Triggering initial restaurant load.",
      );
      context.read<RestaurantBloc>().add(LoadRestaurants(isRefreshing: true));
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<RestaurantBloc>().state;
      if (state is RestaurantLoaded && !state.isLoadingMore && state.hasMore) {
        _logger.d("Scrolled near bottom. Fetching more restaurants...");
        context.read<RestaurantBloc>().add(LoadRestaurants());
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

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
        title: const Text('Restaurants'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: BlocBuilder<RestaurantBloc, RestaurantState>(
        builder: (context, state) {
          // ✅ --- THIS IS THE FINAL, CORRECTED BUILD LOGIC ---

          // Case 1: Handle Initial, Loading (when list is empty), and Error states first.
          if (state is RestaurantInitial) {
            return const Center(child: Text("Loading restaurants..."));
          }
          if (state is RestaurantLoading && state is! RestaurantLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is RestaurantError) {
            _logger.e(
              "RestaurantListPage BlocBuilder received error: ${state.message}",
            );
            return Center(child: Text('Error: ${state.message}'));
          }

          // Case 2: We know the state must be RestaurantLoaded from here on.
          if (state is RestaurantLoaded) {
            if (state.restaurants.isEmpty) {
              return const Center(child: Text('No restaurants found.'));
            }

            // Build the list view using the data from the RestaurantLoaded state.
            return ListView.builder(
              controller: _scrollController,
              itemCount: state.hasMore
                  ? state.restaurants.length + 1
                  : state.restaurants.length,
              itemBuilder: (context, index) {
                if (index >= state.restaurants.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                final restaurant = state.restaurants[index];
                return _buildRestaurantListItem(restaurant, context);
              },
            );
          }

          // Fallback case (should ideally not be reached)
          return const Center(child: Text("Something went wrong."));
        },
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildRestaurantListItem(Restaurant restaurant, BuildContext context) {
    // This helper widget's code is correct and remains unchanged.
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: InkWell(
        onTap: () => context.go('/restaurantsdetail', extra: restaurant),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.asset(
                  restaurant.imageUrl,
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    _logger.e(
                      "Failed to load image asset: ${restaurant.imageUrl}",
                    );
                    return Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.restaurant_menu,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4.0),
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
                    const SizedBox(height: 4.0),
                    Text(
                      restaurant.cuisine,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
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
