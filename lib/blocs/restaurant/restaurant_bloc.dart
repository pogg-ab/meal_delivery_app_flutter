// lib/blocs/restaurant/restaurant_bloc.dart (Fully Corrected with Logger)

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:logger/logger.dart'; // Import the logger

import '../../models/restaurant.dart';
import 'restaurant_event.dart';
import 'restaurant_state.dart';

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  // ✅ 1. ADD LOGGER INSTANCE
  final _logger = Logger(
    printer: PrettyPrinter(methodCount: 1, printTime: false),
  );

  RestaurantBloc() : super(RestaurantInitial()) {
    on<LoadRestaurants>(_onLoadRestaurants);
  }

  Future<void> _onLoadRestaurants(
    LoadRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    final currentState = state;

    if (currentState is RestaurantLoaded &&
        (currentState.isLoadingMore || !currentState.hasMore) &&
        !event.isRefreshing) {
      return;
    }

    try {
      int pageToFetch = 1;
      List<Restaurant> oldRestaurants = [];

      if (event.isRefreshing) {
        emit(RestaurantLoading());
      } else if (currentState is RestaurantLoaded) {
        pageToFetch = currentState.page + 1;
        oldRestaurants = currentState.restaurants;
        emit(currentState.copyWith(isLoadingMore: true));
      } else {
        emit(RestaurantLoading());
      }

      // ✅ 2. CRITICAL FIX: Changed port from 8000 to 8001
      String baseUrl = 'http://72.60.90.233:8001/restaurants';
      String url = '$baseUrl?page=$pageToFetch&limit=20&is_active=true';
      if (event.query != null && event.query!.isNotEmpty) {
        url += '&search=${Uri.encodeComponent(event.query!)}';
      }

      _logger.d("Fetching restaurants from URL: $url"); // Log the exact URL

      final response = await http.get(Uri.parse(url));

      _logger.i("Response Status Code: ${response.statusCode}");
      _logger.d("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> restaurantData = body['data'];
        final meta = body['meta'];

        final List<Restaurant> newRestaurants = restaurantData
            .map((json) => Restaurant.fromJson(json))
            .toList();

        final allRestaurants = oldRestaurants + newRestaurants;
        final bool hasMore = allRestaurants.length < (meta['total'] ?? 0);

        _logger.i(
          "✅ Successfully loaded ${newRestaurants.length} restaurants. Total: ${allRestaurants.length}. Has More: $hasMore.",
        );

        emit(
          RestaurantLoaded(
            restaurants: allRestaurants,
            page: pageToFetch,
            hasMore: hasMore,
          ),
        );
      } else {
        _logger.e(
          "Failed to load restaurants. Server returned non-200 status.",
        );
        // Throw the specific error message you were seeing
        throw Exception(
          'Failed to load restaurants (Status Code: ${response.statusCode})',
        );
      }
    } catch (e, stackTrace) {
      _logger.e(
        "An exception occurred in RestaurantBloc",
        error: e,
        stackTrace: stackTrace,
      );
      emit(RestaurantError(message: e.toString()));
    }
  }
}
