import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_bloc.dart'; // Import Bloc
import 'package:meal_ordering_app/models/restaurant.dart'; // Import Restaurant model

// Define a simple model for filter criteria if you don't have one yet
class FilterCriteria {
  final bool? openNow;
  final PriceRange? priceRange;
  final String? cuisine;
  final bool? nearMe;

  FilterCriteria({this.openNow, this.priceRange, this.cuisine, this.nearMe});
}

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
  PriceRange? _selectedPriceRange; // Will hold one of the enum values
  String? _selectedCuisine; // For cuisine filtering
  bool _isNearMeSelected = false; // State for "Near Me"

  // Mock data for cuisines (you'd likely fetch this or have it from your bloc)
  final List<Map<String, dynamic>> _cuisines = [
    {'label': 'American', 'count': 30},
    {'label': 'Armenian', 'count': 2},
    {'label': 'Asian', 'count': 8},
    {'label': 'Bakery', 'count': 6},
    {'label': 'Breakfast', 'count': 41},
    {'label': 'Brunch', 'count': 5},
    {'label': 'Burgers', 'count': 50},
    {'label': 'Caribbean', 'count': 1},
    {'label': 'Chicken', 'count': 19},
    {'label': 'Chinese', 'count': 15},
    {'label': 'Noodles', 'count': 21}, // Added from last update
    {'label': 'Pizza', 'count': 45}, // Added from last update
    {'label': 'Traditional', 'count': 33}, // Added from last update
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Important for modal bottom sheet
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Title and Close Button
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
                onPressed: () => Navigator.of(context).pop(), // Close the modal
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // "Show open restaurants only" Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Show open restaurants only", style: textTheme.titleMedium),
              Switch(
                value: _showOpenRestaurantsOnly,
                onChanged: (value) {
                  setState(() {
                    _showOpenRestaurantsOnly = value;
                  });
                },
                activeColor: colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 20.0),

          // Price Range Filter (Buttons)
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

          // "Near Me" Filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Near Me", style: textTheme.titleMedium),
              Switch(
                value: _isNearMeSelected, // Use the dedicated state variable
                onChanged: (value) {
                  setState(() {
                    _isNearMeSelected = value;
                  });
                },
                activeColor: colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 20.0),

          // Type of Cuisine Filter (Checkboxes)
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
                        "(${cuisine['count']})", // Display the count
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  value: isSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      // For simplicity, allowing single selection for cuisine
                      // If multi-select is needed, you'd use a List<String> for selectedCuisines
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

          // Action Buttons: Reset and Apply Filters
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Reset Button
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Reset all filters to default state
                    setState(() {
                      _showOpenRestaurantsOnly = true; // Default to true
                      _selectedPriceRange = null; // Reset price
                      _selectedCuisine = null; // Reset cuisine
                      _isNearMeSelected = false; // Reset "Near Me"
                      print("Filters Reset");
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colorScheme.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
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
                    // Dispatch the ApplyFilters event to the RestaurantBloc
                    context.read<RestaurantBloc>().add(
                      ApplyFilters(
                        openNow: _showOpenRestaurantsOnly,
                        priceRange: _selectedPriceRange,
                        cuisine: _selectedCuisine,
                        nearMe: _isNearMeSelected, // Pass the nearMe state
                      ),
                    );
                    context.go(
                      '/restaurants',
                    ); // Close the modal after applying
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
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

  // Helper for Price Range Buttons
  Widget _buildPriceButton(String label, PriceRange value) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = _selectedPriceRange == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPriceRange = value; // Set the selected price range
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(25.0),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: textTheme.labelLarge?.copyWith(
                color: isSelected ? colorScheme.primary : Colors.grey.shade600,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (isSelected) // Displaying ETB currency symbol when selected
              Padding(
                padding: const EdgeInsets.only(left: 4.0),
                child: Text(
                  " ETB", // Placeholder for ETB currency
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
