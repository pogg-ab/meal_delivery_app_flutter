// lib/pages/restaurants/restaurant_detail_page.dart (Fully Updated)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/blocs/menu/menu_bloc.dart';
import 'package:meal_ordering_app/blocs/menu/menu_event.dart';
import 'package:meal_ordering_app/blocs/menu/menu_state.dart';
import 'package:meal_ordering_app/models/category.dart';
import 'package:meal_ordering_app/models/menu_item.dart';
import 'package:meal_ordering_app/models/restaurant.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';
import 'package:meal_ordering_app/widgets/menu_item_detail_sheet.dart';

class RestaurantDetailPage extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantDetailPage({Key? key, required this.restaurant})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Provide the MenuBloc to this page and its children
    return BlocProvider(
      create: (context) =>
          MenuBloc()..add(FetchMenuAndCategories(restaurantId: restaurant.id)),
      child: RestaurantDetailView(restaurant: restaurant),
    );
  }
}

class RestaurantDetailView extends StatelessWidget {
  final Restaurant restaurant;
  const RestaurantDetailView({Key? key, required this.restaurant})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(restaurant.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          _buildRestaurantHeader(context),
          const SizedBox(height: 16.0),
          Expanded(
            child: BlocBuilder<MenuBloc, MenuState>(
              builder: (context, state) {
                if (state is MenuLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is MenuError) {
                  return Center(
                    child: Text("Failed to load menu: ${state.message}"),
                  );
                }
                if (state is MenuLoaded) {
                  if (state.categories.isEmpty) {
                    return const Center(
                      child: Text("This restaurant has no menu categories."),
                    );
                  }
                  // Build the tabbed UI
                  return _buildMenuTabs(
                    context,
                    state.categories,
                    state.menuItems,
                  );
                }
                return const SizedBox.shrink(); // Initial state
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: 2, // Restaurants tab
        onTap: (index) {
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
        },
      ),
    );
  }

  Widget _buildMenuTabs(
    BuildContext context,
    List<Category> categories,
    List<MenuItem> allItems,
  ) {
    return DefaultTabController(
      length: categories.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TabBar(
              isScrollable: true,
              tabs: categories
                  .map((category) => Tab(text: category.name))
                  .toList(),
            ),
          ),
          const SizedBox(height: 10.0),
          Expanded(
            child: TabBarView(
              children: categories.map((category) {
                // Filter the menu items that belong to the current category
                final itemsInCategory = allItems
                    .where((item) => item.categoryId == category.id)
                    .toList();

                if (itemsInCategory.isEmpty) {
                  return Center(
                    child: Text("No items in '${category.name}' category."),
                  );
                }

                return ListView.builder(
                  itemCount: itemsInCategory.length,
                  itemBuilder: (context, index) {
                    return _buildMenuItem(itemsInCategory[index], context);
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Your other helper methods (_buildRestaurantHeader, etc.) can be updated to use the restaurant object
  // and placeholder images for menu items.

  Widget _buildRestaurantHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Stack(
      children: [
        Image.asset(
          restaurant
              .imageUrl, // Using the placeholder from the Restaurant model
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 200,
            color: Colors.grey,
            child: const Icon(Icons.restaurant, color: Colors.white),
          ),
        ),
        // ... You can add back the gradient and text overlay if you wish
        Positioned(
          bottom: 8,
          left: 16,
          child: Text(
            restaurant.name,
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(blurRadius: 5)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(MenuItem item, BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          // Using a placeholder icon as API does not provide menu item image
          ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Container(
              width: 80,
              height: 80,
              color: Colors.grey[200],
              child: const Icon(Icons.fastfood, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    item.description,
                    style: textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 2,
                  ),
                ],
                const SizedBox(height: 8.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ETB ${item.price.toStringAsFixed(2)}", // Assuming ETB currency
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: item.isAvailable
                          ? () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) => MenuItemDetailSheet(
                                  menuItem: item,
                                  restaurant: restaurant,
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        item.isAvailable ? "Add" : "Unavailable",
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
