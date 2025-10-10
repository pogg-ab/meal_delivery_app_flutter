// lib/widgets/menu_item_detail_sheet.dart (Fully Updated & Final)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/models/menu_item.dart';
import 'package:meal_ordering_app/models/restaurant.dart';

class MenuItemDetailSheet extends StatefulWidget {
  final MenuItem menuItem;
  final Restaurant restaurant; // This contains the restaurant ID we need

  const MenuItemDetailSheet({
    Key? key,
    required this.menuItem,
    required this.restaurant,
  }) : super(key: key);

  @override
  State<MenuItemDetailSheet> createState() => _MenuItemDetailSheetState();
}

class _MenuItemDetailSheetState extends State<MenuItemDetailSheet> {
  int _quantity = 1;
  String _specialInstructions = "";

  double get _currentTotalPrice {
    return widget.menuItem.price * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.only(
        top: 20.0,
        left: 16.0,
        right: 16.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.menuItem.name,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.menuItem.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            widget.menuItem.description,
                            style: textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 24.0),

            // Note for restaurant
            Text("Special Instructions", style: textTheme.titleMedium),
            const SizedBox(height: 8.0),
            TextField(
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "e.g., no onions, extra sauce...",
                hintStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              onChanged: (value) {
                _specialInstructions = value;
              },
            ),
            const SizedBox(height: 24.0),

            // Quantity Selector and Add to Cart Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Quantity Selector
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(25.0),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                      ),
                      Text(_quantity.toString(), style: textTheme.titleMedium),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => _quantity++),
                      ),
                    ],
                  ),
                ),

                // Add to Cart Button
                ElevatedButton(
                  onPressed: () {
                    // ✅ --- THIS IS THE CRITICAL CHANGE ---
                    // Dispatch the AddToCart event with the restaurant ID
                    context.read<CartBloc>().add(
                      AddToCart(
                        menuItem: widget.menuItem,
                        quantity: _quantity,
                        // Pass the restaurant's ID from the widget property
                        restaurantId: widget.restaurant.id,
                        selectedOptions:
                            [], // Options are not supported by the current API
                        specialInstructions:
                            _specialInstructions.trim().isNotEmpty
                            ? _specialInstructions.trim()
                            : null,
                      ),
                    );
                    // ✅ --- END OF CHANGE ---

                    Fluttertoast.showToast(
                      msg: '${widget.menuItem.name} added to cart!',
                      backgroundColor: Colors.green,
                    );

                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 14.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: Text(
                    "Add to Cart - ETB ${_currentTotalPrice.toStringAsFixed(2)}",
                    style: textTheme.labelLarge?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
