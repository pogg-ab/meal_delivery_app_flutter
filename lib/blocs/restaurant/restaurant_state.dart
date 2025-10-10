// lib/blocs/restaurant/restaurant_state.dart

import '../../models/restaurant.dart';

abstract class RestaurantState {}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantLoaded extends RestaurantState {
  final List<Restaurant> restaurants;
  final int page;
  final bool hasMore;
  final bool isLoadingMore; // To show bottom loader

  RestaurantLoaded({
    required this.restaurants,
    this.page = 1,
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  // Helper to easily create a new state from the old one
  RestaurantLoaded copyWith({
    List<Restaurant>? restaurants,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return RestaurantLoaded(
      restaurants: restaurants ?? this.restaurants,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class RestaurantError extends RestaurantState {
  final String message;
  RestaurantError({required this.message});
}
