import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';
import 'package:meal_ordering_app/core/theme.dart';
import 'package:meal_ordering_app/models/menu_item.dart';

class FoodPreparationPage extends StatefulWidget {
  const FoodPreparationPage({super.key});

  @override
  State<FoodPreparationPage> createState() => _FoodPreparationPageState();
}

class _FoodPreparationPageState extends State<FoodPreparationPage> {
  int _selectedIndex = 2;
  bool _startImmediately = true;
  TimeOfDay? _selectedTime;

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

  Future<void> _pickTime() async {
    final TimeOfDay now = TimeOfDay.now();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: now,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Use a default MenuItem if none is provided
    final defaultMenuItem = MenuItem(
      id: 'default',
      name: 'Delicious Meal',
      description: 'A tasty dish prepared just for you.',
      imageUrl: '',
      categoryId: '',
      price: 1000,
      isAvailable: true,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Preparation Options"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              defaultMenuItem.name,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            Text(defaultMenuItem.description, style: textTheme.bodyMedium),
            const SizedBox(height: 16),
            Text(
              "Price: \$${defaultMenuItem.price.toStringAsFixed(2)}",
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Radio options
            RadioListTile<bool>(
              value: true,
              groupValue: _startImmediately,
              onChanged: (value) {
                setState(() {
                  _startImmediately = true;
                });
              },
              title: const Text("Start Immediately"),
              activeColor: colorScheme.primary,
            ),
            RadioListTile<bool>(
              value: false,
              groupValue: _startImmediately,
              onChanged: (value) {
                setState(() {
                  _startImmediately = false;
                });
              },
              title: const Text("Start After Some Minutes"),
              activeColor: colorScheme.primary,
            ),

            if (!_startImmediately) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Set time",
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedTime != null
                          ? _selectedTime!.format(context)
                          : "No time selected",
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => setState(() {
                            _selectedTime = null;
                          }),
                          child: const Text("Cancel"),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _pickTime,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                          ),
                          child: const Text("Set"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const Spacer(),

            // Add to Cart button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Always add defaultMenuItem to cart
                  context.read<CartBloc>().add(
                    AddToCart(
                      menuItem: defaultMenuItem,
                      quantity: 1,
                      selectedOptions: [],
                      specialInstructions: "", restaurantId: '',
                    ),
                  );
                  // Navigate to the CartPage
                  context.go('/cart');
                },
                child: const Text("Confirm Preparation"),
              ),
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
}
