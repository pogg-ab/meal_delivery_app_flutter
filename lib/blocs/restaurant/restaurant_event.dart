// lib/blocs/restaurant/restaurant_event.dart
part of 'restaurant_bloc.dart';

sealed class RestaurantEvent {}

class LoadRestaurants extends RestaurantEvent {}

class SearchRestaurants extends RestaurantEvent {
  final String query;
  SearchRestaurants({required this.query});
}

// New event to apply filters
class ApplyFilters extends RestaurantEvent {
  final bool? openNow;
  final PriceRange? priceRange; // Use the enum we defined
  final String? cuisine;
  final bool? nearMe; // Add nearMe if you plan to implement it

  ApplyFilters({this.openNow, this.priceRange, this.cuisine, this.nearMe});
}

// Add other events as needed, e.g., FilterRestaurantsByCategory, RefreshRestaurants
