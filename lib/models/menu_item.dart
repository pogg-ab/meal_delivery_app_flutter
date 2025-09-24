// lib/models/menu_item.dart
class MenuItem {
  final String id;
  final String name;
  final String description;
  final double basePrice; // The base price of the item
  final String imageUrl;
  final bool availability;

  // Customization Options
  final List<OptionGroup>
  optionGroups; // List of groups like Size, Topping, etc.

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.imageUrl,
    this.availability = true,
    this.optionGroups = const [], required double price,
  });
}

// Model for a group of options (e.g., "Size", "Topping")
class OptionGroup {
  final String name;
  final bool isRequired; // Pick 1 or Optional
  final List<OptionItem> options;

  OptionGroup({
    required this.name,
    this.isRequired = false, // Default to optional
    required this.options,
  });
}

// Model for an individual option within a group (e.g., "Large" size, "Corn" topping)
class OptionItem {
  final String name;
  final double price; // Additional price for this option
  final bool isDefault; // Whether this option is selected by default
  final bool isMultiSelect; // For toppings, where multiple can be selected

  OptionItem({
    required this.name,
    this.price = 0.0,
    this.isDefault = false,
    this.isMultiSelect = false,
  });
}
