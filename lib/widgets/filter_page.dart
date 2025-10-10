// lib/widgets/filter_page.dart (Fully Updated & Error-Free)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_event.dart';

// Enum for Price Range for better type safety
enum PriceRange { low, middle, high }

class FilterPage extends StatefulWidget {
  const FilterPage({Key? key}) : super(key: key);

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  // State variables to hold selected filter options
  bool _showOpenRestaurantsOnly = true;
  PriceRange? _selectedPriceRange;
  String? _selectedCuisine;
  bool _isNearMeSelected = false;

  // Your mock data for the UI remains the same
  final List<Map<String, dynamic>> _cuisines = [
    {'label': 'American', 'count': 30},
    {'label': 'Pizza', 'count': 45},
    {'label': 'Traditional', 'count': 33},
    {'label': 'Burgers', 'count': 50},
    {'label': 'Noodles', 'count': 21},
    // ... other cuisines
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Filters",
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // "Show open restaurants only" Toggle
          // Note: The API call in the BLoC already defaults to is_active=true,
          // so this switch is currently for UI purposes.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Show open restaurants only", style: textTheme.titleMedium),
              Switch(
                value: _showOpenRestaurantsOnly,
                onChanged: (value) =>
                    setState(() => _showOpenRestaurantsOnly = value),
                activeColor: colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 20.0),

          // Price Range Filter (UI only, as API does not support it)
          Text("Price Range", style: textTheme.titleMedium),
          const SizedBox(height: 8.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPriceButton("Low", PriceRange.low),
              _buildPriceButton("Middle", PriceRange.middle),
              _buildPriceButton("High", PriceRange.high),
            ],
          ),
          const SizedBox(height: 20.0),

          // "Near Me" Filter (UI only, as API does not support it)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Near Me", style: textTheme.titleMedium),
              Switch(
                value: _isNearMeSelected,
                onChanged: (value) => setState(() => _isNearMeSelected = value),
                activeColor: colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 20.0),

          // Type of Cuisine Filter
          Text("Type of Cuisine", style: textTheme.titleMedium),
          const SizedBox(height: 8.0),
          Expanded(
            child: ListView.builder(
              itemCount: _cuisines.length,
              itemBuilder: (context, index) {
                final cuisine = _cuisines[index];
                final isSelected = _selectedCuisine == cuisine['label'];
                return CheckboxListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(cuisine['label'], style: textTheme.bodyLarge),
                      Text(
                        "(${cuisine['count']})",
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  value: isSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      _selectedCuisine = value == true
                          ? cuisine['label']
                          : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.trailing,
                  activeColor: colorScheme.primary,
                  contentPadding: EdgeInsets.zero,
                );
              },
            ),
          ),
          const SizedBox(height: 20.0),

          // Action Buttons
          Row(
            children: [
              // Reset Button
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _showOpenRestaurantsOnly = true;
                      _selectedPriceRange = null;
                      _selectedCuisine = null;
                      _isNearMeSelected = false;
                    });
                    // Also clear any active search in the BLoC
                    context.read<RestaurantBloc>().add(
                      LoadRestaurants(isRefreshing: true, query: ''),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colorScheme.primary, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                  ),
                  child: Text(
                    "Reset",
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              // Apply Button
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // ✅ CORRECTED: Dispatch the new LoadRestaurants event.
                    // We use the selected cuisine as the search query.
                    context.read<RestaurantBloc>().add(
                      LoadRestaurants(
                        query: _selectedCuisine,
                        isRefreshing: true, // Start a new search
                      ),
                    );

                    // Navigate to the restaurant list to see the results.
                    // Close the modal first, then navigate.
                    Navigator.of(context).pop();
                    context.go('/restaurants');
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                  ),
                  child: Text(
                    "Apply Filters",
                    style: textTheme.labelLarge?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper for Price Range Buttons (No logic changes needed)
  Widget _buildPriceButton(String label, PriceRange value) {
    final isSelected = _selectedPriceRange == value;
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => setState(() => _selectedPriceRange = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(25.0),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? colorScheme.primary : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}
