// lib/blocs/restaurant/restaurant_event.dart (Updated)

abstract class RestaurantEvent {}

class LoadRestaurants extends RestaurantEvent {
  final String? query; // To handle search
  final bool
  isRefreshing; // To reset the list for a new search or pull-to-refresh

  LoadRestaurants({this.query, this.isRefreshing = false});
}
