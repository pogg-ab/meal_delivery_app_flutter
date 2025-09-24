// lib/blocs/restaurant/restaurant_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:meal_ordering_app/blocs/restaurant/restaurant_state.dart';
import 'package:meal_ordering_app/models/restaurant.dart';
import 'package:meal_ordering_app/widgets/filter_page.dart'; // Import PriceRange enum

part 'restaurant_event.dart';
// part 'restaurant_state.dart';

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  // In a real app, you'd have repositories here.
  // For mock data, we'll keep a copy of all restaurants.
  List<Restaurant> _allRestaurants = []; // Store the complete list

  RestaurantBloc() : super(RestaurantInitial()) {
    on<LoadRestaurants>(_onLoadRestaurants);
    on<SearchRestaurants>(_onSearchRestaurants);
    on<ApplyFilters>(_onApplyFilters);
  }

  Future<void> _onLoadRestaurants(
    LoadRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(RestaurantLoading());
    try {
      // TODO: Replace with actual data fetching from repository
      // Fetch all restaurants and store them
      _allRestaurants = await _fetchMockRestaurants(); // Simulate fetching all
      emit(RestaurantLoaded(restaurants: _allRestaurants));
    } catch (e) {
      emit(RestaurantError(message: e.toString()));
    }
  }

  Future<void> _onSearchRestaurants(
    SearchRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(RestaurantLoading());
    try {
      // Perform search on the _allRestaurants list
      final filteredList = _allRestaurants
          .where(
            (restaurant) =>
                restaurant.name.toLowerCase().contains(
                  event.query.toLowerCase(),
                ) ||
                restaurant.cuisine.toLowerCase().contains(
                  event.query.toLowerCase(),
                ),
          )
          .toList();
      emit(RestaurantLoaded(restaurants: filteredList));
    } catch (e) {
      emit(RestaurantError(message: "Search failed: ${e.toString()}"));
    }
  }

  Future<void> _onApplyFilters(
    ApplyFilters event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(RestaurantLoading());
    try {
      // Start with the full list of restaurants
      List<Restaurant> filteredRestaurants = List.from(_allRestaurants);

      // Apply "Open Now" filter
      if (event.openNow != null && event.openNow!) {
        // For mock data, we don't have real-time opening status.
        // If you had a 'isOpen' property in Restaurant, you'd filter by that.
        // For demonstration, let's assume we can't filter by this with mock data alone.
        // Or you could hardcode some to be "open" if you need to test.
      }

      // Apply Cuisine filter
      if (event.cuisine != null && event.cuisine!.isNotEmpty) {
        filteredRestaurants = filteredRestaurants
            .where(
              (r) => r.cuisine.toLowerCase() == event.cuisine!.toLowerCase(),
            )
            .toList();
      }

      // Apply Price Range filter
      if (event.priceRange != null) {
        // This is a bit abstract without specific price properties in Restaurant model.
        // For mock data, we'd need to define how 'Low', 'Middle', 'High' map to restaurants.
        // Example: if you had a 'priceCategory' property in Restaurant.
        // filteredRestaurants = filteredRestaurants.where((r) => r.priceCategory == event.priceRange).toList();
        print(
          "Price range filter applied (logic needs to be defined for mock data)",
        );
      }

      // Apply "Near Me" filter
      if (event.nearMe != null && event.nearMe!) {
        // For mock data, we'll need to simulate this or assume all are "near" for now.
        // If you had restaurant coordinates and user location, you'd calculate distance.
        print(
          "\"Near Me\" filter applied (logic needs to be defined for mock data)",
        );
      }

      emit(RestaurantLoaded(restaurants: filteredRestaurants));
    } catch (e) {
      emit(
        RestaurantError(message: "Failed to apply filters: ${e.toString()}"),
      );
    }
  }

  // Mock function to simulate fetching all restaurants
  Future<List<Restaurant>> _fetchMockRestaurants() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    // Return the complete list of mock data
    return [
      Restaurant(
        id: "r1",
        name: "Bamsu Restaurant",
        imageUrl: "assets/images/bamsu_food.png",
        rating: 4.1,
        deliveryTime: 20,
        cuisine: "Sandwich",
      ),
      Restaurant(
        id: "r2",
        name: "B Fresh Coffee",
        imageUrl: "assets/images/fresh_coffee.png",
        rating: 4.5,
        deliveryTime: 30,
        cuisine: "Coffee",
      ),
      Restaurant(
        id: "r3",
        name: "Loran Seafood",
        imageUrl: "assets/images/seafood_dish.png",
        rating: 4.2,
        deliveryTime: 30,
        cuisine: "Seafood",
      ),
      Restaurant(
        id: "r4",
        name: "Laura Green",
        imageUrl: "assets/images/green_salad.png",
        rating: 4.7,
        deliveryTime: 30,
        cuisine: "Healthy",
        deal: "Sale up to 50%",
      ),
      Restaurant(
        id: "r5",
        name: "Little Milk",
        imageUrl: "assets/images/milk_bottle.png",
        rating: 4.8,
        deliveryTime: 15,
        cuisine: "Drinks",
        deal: "Sale up to 50%",
      ),
      Restaurant(
        id: "r6",
        name: "Pasta E'molze",
        imageUrl: "assets/images/pasta.png",
        rating: 4.7,
        deliveryTime: 30,
        cuisine: "Italian",
        deal: "Sale up to 50%",
      ),
      Restaurant(
        id: "r7",
        name: "Boss Burger (summit)",
        imageUrl: "assets/images/burger.png",
        rating: 4.2,
        deliveryTime: 2,
        cuisine: "Fastfood",
        deal: "Fasting burgers discount",
      ),
      Restaurant(
        id: "r8",
        name: "Bamsu Restaurant",
        imageUrl: "assets/images/bamsu_food.png",
        rating: 3.0,
        deliveryTime: 2.5,
        cuisine: "Chicken Salad & Sandwich",
      ),
      Restaurant(
        id: "r9",
        name: "Spicy Noodle House",
        imageUrl: "assets/images/noodles.png",
        rating: 4.0,
        deliveryTime: 25,
        cuisine: "Noodles",
      ),
      Restaurant(
        id: "r10",
        name: "Burger Joint",
        imageUrl: "assets/images/burger.png",
        rating: 4.3,
        deliveryTime: 22,
        cuisine: "Burger",
      ),
      Restaurant(
        id: "r11",
        name: "Pizza Palace",
        imageUrl: "assets/images/pizza.png",
        rating: 4.6,
        deliveryTime: 28,
        cuisine: "Pizza",
      ),
      Restaurant(
        id: "r12",
        name: "Traditional Eats",
        imageUrl: "assets/images/traditional.png",
        rating: 4.4,
        deliveryTime: 35,
        cuisine: "Traditional",
      ),
    ];
  }
}
