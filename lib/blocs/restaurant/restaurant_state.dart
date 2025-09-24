// lib/blocs/restaurant/restaurant_state.dart
import 'package:meal_ordering_app/models/restaurant.dart';

// part 'restaurant_bloc.dart';

sealed class RestaurantState {}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantLoaded extends RestaurantState {
  final List<Restaurant> restaurants;
  RestaurantLoaded({required this.restaurants});
}

class RestaurantError extends RestaurantState {
  final String message;
  RestaurantError({required this.message});
}
