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
                  return _buildMenuTabs(
                    context,
                    state.categories,
                    state.menuItems,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          switch (index) {
            case 0: context.go('/'); break;
            case 1: context.go('/orders'); break;
            case 2: context.go('/restaurants'); break;
            case 3: context.go('/cart'); break;
            case 4: context.go('/account'); break;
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

  Widget _buildRestaurantHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Stack(
      children: [
        Image.asset(
          'assets/images/resturant.jpg',
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 200,
            color: Colors.grey,
            child: const Icon(Icons.restaurant, color: Colors.white),
          ),
        ),
        // ✅ ADDED: Gradient for better text readability
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.5, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Text(
            restaurant.name,
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Image.asset(
              'assets/images/doro-wat.jpg',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[200],
                  child: const Icon(Icons.fastfood, color: Colors.grey),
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
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "ETB ${item.price.toStringAsFixed(2)}",
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    // ✅ CHANGED: Styled the button for consistency
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: item.isAvailable ? colorScheme.primary : Colors.grey,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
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