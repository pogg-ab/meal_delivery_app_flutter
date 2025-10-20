import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/blocs/notification/notification_bloc.dart';
import 'package:meal_ordering_app/blocs/notification/notification_event.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_event.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_state.dart';
import 'package:meal_ordering_app/models/menu_item.dart';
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
  List<Map<String, dynamic>>? _featuredItems;
  bool _isFetchingFeatured = false;
  String _searchQuery = '';

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0: context.go('/'); break;
      case 1: context.go('/orders'); break;
      case 2: context.go('/restaurants'); break;
      case 3: context.go('/cart'); break;
      case 4: context.go('/account'); break;
    }
  }

  @override
  void initState() {
    super.initState();
    _logger.i("HomePage initState: Triggering initial restaurant load.");
    context.read<RestaurantBloc>().add(LoadRestaurants(isRefreshing: true));
  }
  
  Future<void> _fetchFeaturedItems(List<Restaurant> restaurants) async {
    if (_isFetchingFeatured || _featuredItems != null) return;
    if (mounted) setState(() => _isFetchingFeatured = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken');
      if (token == null) throw Exception('Auth token not found.');
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
      
      final List<Map<String, dynamic>> fetchedItemsList = [];
      final restaurantsToFetch = restaurants.take(3).toList();

      for (final restaurant in restaurantsToFetch) {
        final menuItems = await _fetchMenuForRestaurant(restaurant.id, headers);
        fetchedItemsList.addAll(menuItems
            .take(2)
            .map((item) => {'restaurant': restaurant, 'menuItem': item}));
      }

      if (mounted) {
        setState(() {
          _featuredItems = fetchedItemsList;
          _isFetchingFeatured = false;
        });
      }
    } catch (e) {
      _logger.e("Error fetching featured items: $e");
      if (mounted) {
        setState(() {
          _featuredItems = [];
          _isFetchingFeatured = false;
        });
      }
    }
  }
  
  Future<List<MenuItem>> _fetchMenuForRestaurant(String restaurantId, Map<String, String> headers) async {
    final url = Uri.parse('http://72.60.90.233:8001/menu-items/restaurant/$restaurantId');
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => MenuItem.fromJson(json)).toList();
    } else {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        leading: IconButton(icon: const Icon(Icons.location_on_outlined), onPressed: () {}),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => const FilterPage()),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              context.read<NotificationBloc>().add(LoadNotifications());
              context.go('/notifications');
            },
          ),
        ],
      ),
      body: BlocListener<RestaurantBloc, RestaurantState>(
        listener: (context, state) {
          if (state is RestaurantLoaded && state.page == 1) {
            _fetchFeaturedItems(state.restaurants);
          }
        },
        child: BlocBuilder<RestaurantBloc, RestaurantState>(
          builder: (context, state) {
            if (state is RestaurantLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is RestaurantError) {
              return Center(child: Text(state.message));
            }
            if (state is RestaurantLoaded) {
              final lowerCaseQuery = _searchQuery.toLowerCase();
              final filteredRestaurants = state.restaurants.where((r) => r.name.toLowerCase().contains(lowerCaseQuery)).toList();
              final filteredMenuItems = _featuredItems?.where((itemData) {
                final menuItem = itemData['menuItem'] as MenuItem;
                return menuItem.name.toLowerCase().contains(lowerCaseQuery);
              }).toList();

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        decoration: const InputDecoration(hintText: "Search restaurants or foods", prefixIcon: Icon(Icons.search)),
                        onChanged: (value) => setState(() => _searchQuery = value),
                      ),
                    ),
                    
                    _buildSectionHeader(title: "Popular Dishes"),
                    if (_isFetchingFeatured)
                      const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))
                    else if (filteredMenuItems == null || filteredMenuItems.isEmpty)
                      SizedBox(height: 100, child: Center(child: Text(_searchQuery.isEmpty ? "No popular dishes available." : "No dishes found for '$_searchQuery'")))
                    else
                      _buildMenuItemsHorizontalList(filteredMenuItems),
                    
                    const SizedBox(height: 20.0),
                    _buildAppDescription(),
                    const SizedBox(height: 20.0),

                    _buildSectionHeader(
                      title: "All Restaurants",
                      onSeeAllPressed: () => context.go('/restaurants'),
                    ),
                    if (filteredRestaurants.isEmpty)
                      Padding(padding: const EdgeInsets.all(32.0), child: Center(child: Text(_searchQuery.isEmpty ? "No restaurants found." : "No restaurants found for '$_searchQuery'"))),
                    
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredRestaurants.length,
                      itemBuilder: (context, index) => _buildRestaurantCard(filteredRestaurants[index], context),
                    ),
                    const SizedBox(height: 80.0),
                  ],
                ),
              );
            }
            return const Center(child: Text("An unknown error occurred."));
          },
        ),
      ),
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          int cartItemCount = 0;
          if (state is CartLoaded) cartItemCount = state.items.length;
          return CustomBottomNavigationBar(currentIndex: _selectedIndex, onTap: _onItemTapped);
        },
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    VoidCallback? onSeeAllPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (onSeeAllPressed != null)
            TextButton(
              onPressed: onSeeAllPressed,
              child: Text("See All", style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).primaryColor)),
            ),
        ],
      ),
    );
  }

  Widget _buildAppDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            const Icon(Icons.electric_moped, size: 40, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Discover Local Flavors", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("Your next favorite meal is just a tap away, delivered fast.", style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.9))),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItemsHorizontalList(List<Map<String, dynamic>> items) {
    return SizedBox(
      height: 240.0,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final restaurant = items[index]['restaurant'] as Restaurant;
          final menuItem = items[index]['menuItem'] as MenuItem;
          return _buildMenuItemCard(menuItem: menuItem, restaurant: restaurant);
        },
      ),
    );
  }
  
  Widget _buildMenuItemCard({required MenuItem menuItem, required Restaurant restaurant}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return SizedBox(
      width: 180,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16.0)),
              // ✅ CHANGED: Using your exact file name
              child: Image.asset(
                'assets/images/doro-wat.jpg',
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => _buildImagePlaceholder(),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(menuItem.name, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('From ${restaurant.name}', style: textTheme.bodySmall?.copyWith(color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0).copyWith(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(currencyFormat.format(menuItem.price), style: textTheme.titleSmall?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold)),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: colorScheme.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: EdgeInsets.zero),
                    icon: const Icon(Icons.add, color: Colors.white, size: 20),
                    onPressed: () {
                      context.read<CartBloc>().add(AddToCart(menuItem: menuItem, quantity: 1, restaurantId: restaurant.id));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${menuItem.name} added to cart!'), duration: const Duration(seconds: 2)));
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(height: 120, width: double.infinity, color: Colors.grey[200], child: Icon(Icons.ramen_dining, color: Colors.grey[400], size: 50));
  }

  Widget _buildRestaurantCard(Restaurant restaurant, BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.1),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go('/restaurantsdetail', extra: restaurant),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16.0)),
                  // ✅ CHANGED: Using your exact file name
                  child: Image.asset(
                    'assets/images/resturant.jpg',
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      height: 160,
                      color: Colors.grey[200],
                      child: const Icon(Icons.restaurant_menu, color: Colors.grey),
                    ),
                  ),
                ),
                if (restaurant.deal.isNotEmpty)
                  Positioned(
                    top: 12,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                      ),
                      child: Text(
                        restaurant.deal,
                        style: textTheme.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6.0),
                  Row(
                    children: [
                      Icon(Icons.star_rate_rounded, color: Colors.amber, size: 18),
                      const SizedBox(width: 4.0),
                      Text(restaurant.rating.toString(), style: textTheme.bodySmall),
                      const Text('  •  ', style: TextStyle(color: Colors.grey)),
                      Icon(Icons.timer_outlined, color: Colors.grey[600], size: 16),
                      const SizedBox(width: 4.0),
                      Text("${restaurant.deliveryTime} mins", style: textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}