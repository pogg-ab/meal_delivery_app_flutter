import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/models/menu_item.dart'; // Import your MenuItem model
import 'package:meal_ordering_app/models/restaurant.dart'; // Needed for Restaurant model if you pass it
import 'package:collection/collection.dart'; // For firstWhereOrNull
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart'; // Import CartBloc
// Import CartEvent
// Import CartState
// Import CartItem
// For generating unique IDs

// --- Mock Data ---
// You'll likely want to fetch this data from your API/Bloc, but for now,
// we'll use inline data for demonstration.
// NOTE: Ensure these image paths are correct in your assets.

class MenuItemDetailSheet extends StatefulWidget {
  final MenuItem menuItem;
  final Restaurant restaurant; // Pass restaurant context if needed

  const MenuItemDetailSheet({
    Key? key,
    required this.menuItem,
    required this.restaurant,
  }) : super(key: key);

  @override
  State<MenuItemDetailSheet> createState() => _MenuItemDetailSheetState();
}

class _MenuItemDetailSheetState extends State<MenuItemDetailSheet> {
  String? _selectedSize;
  final Set<String> _selectedToppings = {};
  String? _selectedSpiciness;
  int _quantity = 1;
  String _specialInstructions = "";

  @override
  void initState() {
    super.initState();
    _initializeDefaults();
  }

  void _initializeDefaults() {
    final defaultSizeOption = widget.menuItem.optionGroups
        .firstWhereOrNull((group) => group.name.toLowerCase() == 'size')
        ?.options
        .firstWhereOrNull((option) => option.isDefault);
    if (defaultSizeOption != null) _selectedSize = defaultSizeOption.name;

    for (var group in widget.menuItem.optionGroups) {
      if (group.name.toLowerCase() == 'topping') {
        for (var option in group.options) {
          if (option.isDefault) _selectedToppings.add(option.name);
        }
      }
    }

    final defaultSpicinessOption = widget.menuItem.optionGroups
        .firstWhereOrNull((group) => group.name.toLowerCase() == 'spiciness')
        ?.options
        .firstWhereOrNull((option) => option.isDefault);
    if (defaultSpicinessOption != null)
      _selectedSpiciness = defaultSpicinessOption.name;
  }

  double get _currentTotalPrice {
    double total = widget.menuItem.basePrice;

    // Add price for selected size
    if (_selectedSize != null) {
      final sizeOption = widget.menuItem.optionGroups
          .firstWhereOrNull((group) => group.name.toLowerCase() == 'size')
          ?.options
          .firstWhereOrNull((option) => option.name == _selectedSize);
      if (sizeOption != null) total += sizeOption.price;
    }

    // Add prices for selected toppings
    for (var topping in _selectedToppings) {
      final toppingOption = widget.menuItem.optionGroups
          .firstWhereOrNull((group) => group.name.toLowerCase() == 'topping')
          ?.options
          .firstWhereOrNull((option) => option.name == topping);
      if (toppingOption != null) total += toppingOption.price;
    }

    // Add price for selected spiciness
    if (_selectedSpiciness != null) {
      final spicinessOption = widget.menuItem.optionGroups
          .firstWhereOrNull((group) => group.name.toLowerCase() == 'spiciness')
          ?.options
          .firstWhereOrNull((option) => option.name == _selectedSpiciness);
      if (spicinessOption != null) total += spicinessOption.price;
    }

    return total * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.only(
        top: 8.0,
        left: 16.0,
        right: 16.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16.0,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.menuItem.name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.menuItem.description,
                      style: textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "Base price",
                  style: textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
                const SizedBox(width: 4.0),
                Text(
                  "\$${widget.menuItem.basePrice.toStringAsFixed(2)}",
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // Size Selection
            _buildOptionGroupHeader("Size (Pick 1)", textTheme),
            _buildRadioButtonGroup(
              options:
                  widget.menuItem.optionGroups
                      .firstWhereOrNull(
                        (group) => group.name.toLowerCase() == 'size',
                      )
                      ?.options ??
                  [],
              selectedValue: _selectedSize,
              onChanged: (value) => setState(() => _selectedSize = value),
            ),
            const SizedBox(height: 16.0),

            // Topping Selection
            _buildOptionGroupHeader("Topping (Optional)", textTheme),
            Column(
              children: widget.menuItem.optionGroups
                  .firstWhereOrNull(
                    (group) => group.name.toLowerCase() == 'topping',
                  )!
                  .options
                  .map((option) {
                    final isSelected = _selectedToppings.contains(option.name);
                    return CheckboxListTile(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              option.name,
                              style: textTheme.bodyLarge,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            option.price > 0
                                ? "+ \$${option.price.toStringAsFixed(2)}"
                                : "",
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      value: isSelected,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true)
                            _selectedToppings.add(option.name);
                          else
                            _selectedToppings.remove(option.name);
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: colorScheme.primary,
                      contentPadding: EdgeInsets.zero,
                    );
                  })
                  .toList(),
            ),
            const SizedBox(height: 16.0),

            // Spiciness Selection
            _buildOptionGroupHeader("Spiciness (Pick 1)", textTheme),
            _buildRadioButtonGroup(
              options:
                  widget.menuItem.optionGroups
                      .firstWhereOrNull(
                        (group) => group.name.toLowerCase() == 'spiciness',
                      )
                      ?.options ??
                  [],
              selectedValue: _selectedSpiciness,
              onChanged: (value) => setState(() => _selectedSpiciness = value),
            ),
            const SizedBox(height: 20.0),

            // Note for restaurant
            Text("Note for restaurant", style: textTheme.titleMedium),
            TextField(
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Special note",
                hintStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey),
                contentPadding: const EdgeInsets.all(12.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              onChanged: (value) {
                _specialInstructions = value;
              },
            ),
            const SizedBox(height: 20.0),

            // Quantity Selector and Add to Cart Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Quantity Selector
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, size: 20),
                            onPressed: _quantity > 1
                                ? () => setState(() => _quantity--)
                                : null,
                          ),
                          SizedBox(
                            width: 40,
                            child: Center(
                              child: Text(
                                _quantity.toString(),
                                style: textTheme.titleMedium,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, size: 20),
                            onPressed: () => setState(() => _quantity++),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Add to Cart Button
                // ... inside MenuItemDetailSheet's build method, find the "Add to cart" button ...
                ElevatedButton(
                  onPressed: () {
                    // Dispatch the AddToCart event to the CartBloc
                    // (Make sure CartBloc is provided in app.dart)
                    context.read<CartBloc>().add(
                      AddToCart(
                        menuItem: widget.menuItem,
                        quantity: _quantity,
                        selectedOptions: [
                          if (_selectedSize != null) _selectedSize!,
                          ..._selectedToppings,
                          if (_selectedSpiciness != null) _selectedSpiciness!,
                        ].where((option) => option.isNotEmpty).toList(),
                        specialInstructions: _specialInstructions.isNotEmpty
                            ? _specialInstructions
                            : null,
                      ),
                    );

                    // Show a confirmation message
                    // ScaffoldMessenger.of(context).showSnackBar(
                    //   // SnackBar(
                    //   //   content: Text('${widget.menuItem.name} added to cart!'),
                    //   //   duration: const Duration(seconds: 1),
                    //   // ),
                    // );

                    // <<< NAVIGATION CHANGE: Navigate to DiningExperiencePage >>>
                    // Pop the current modal first
                    Navigator.of(context).pop();
                    // Then navigate to the Dining Experience Page
                    // Note: If you're using GoRouter, you might need context.go('/'),
                    // but navigating back to the root might be intended.
                    // If you want to go to the *root* of the app (DiningExperiencePage):
                    context.go(
                      '/dining_experience',
                    ); // Assuming '/' leads to DiningExperiencePage
                    // If you want to go to the *HomePage* after adding:
                    // context.go('/home');
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 12.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: Text(
                    // Changing the button text as requested, e.g., to "Continue Browsing" or just reflecting the action.
                    // If it navigates away, "Add and Continue" or similar might make sense.
                    // For now, let's keep it clear about the addition and price.
                    "Add to cart (\$${_currentTotalPrice.toStringAsFixed(2)})",
                    style: textTheme.labelLarge?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
            // Add padding at the bottom if the keyboard is not showing
            SizedBox(
              height: MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : 30,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioButtonGroup({
    required List<OptionItem> options,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      children: options.map((option) {
        final isSelected = selectedValue == option.name;
        return Row(
          children: [
            Radio<String>(
              value: option.name,
              groupValue: selectedValue,
              onChanged: onChanged,
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    option.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (option.price > 0)
                    Text(
                      "+ \$${option.price.toStringAsFixed(2)}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.green.shade700,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildOptionGroupHeader(String title, TextTheme textTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textTheme.titleMedium),
        // Show a checkmark if a required option is selected
        if (title.contains('(Pick 1)') &&
            ((title.toLowerCase().contains('size') && _selectedSize != null) ||
                (title.toLowerCase().contains('spiciness') &&
                    _selectedSpiciness != null)))
          Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
      ],
    );
  }
}
