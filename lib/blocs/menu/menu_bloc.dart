// lib/blocs/menu/menu_bloc.dart (CORRECTED)

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ 1. IMPORT THIS

import '../../models/category.dart';
import '../../models/menu_item.dart';
import 'menu_event.dart';
import 'menu_state.dart';

class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final _logger = Logger();

  MenuBloc() : super(MenuInitial()) {
    on<FetchMenuAndCategories>(_onFetchMenuAndCategories);
  }

  Future<void> _onFetchMenuAndCategories(
    FetchMenuAndCategories event,
    Emitter<MenuState> emit,
  ) async {
    emit(MenuLoading());
    _logger.i(
      "Fetching menu and categories for restaurant ID: ${event.restaurantId}",
    );

    try {
      // ✅ 2. GET THE TOKEN FROM STORAGE
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken');

      if (token == null) {
        throw Exception('Authentication token not found. User must be logged in.');
      }
      
      // ✅ 3. CREATE THE AUTHENTICATION HEADERS
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final categoriesUrl = Uri.parse(
        'http://72.60.90.233:8001/categories/restaurant/${event.restaurantId}',
      );
      final menuItemsUrl = Uri.parse(
        'http://72.60.90.233:8001/menu-items/restaurant/${event.restaurantId}',
      );

      // ✅ 4. USE THE HEADERS IN YOUR REQUESTS
      final responses = await Future.wait([
        http.get(categoriesUrl, headers: headers),
        http.get(menuItemsUrl, headers: headers),
      ]);

      // ... The rest of your parsing logic remains the same ...
      // (It's already excellent)

      final categoriesResponse = responses[0];
      final menuItemsResponse = responses[1];

      if (categoriesResponse.statusCode == 200 &&
          menuItemsResponse.statusCode == 200) {
        final List<dynamic> categoriesJson = jsonDecode(categoriesResponse.body);
        final List<Category> categories = categoriesJson.map((json) => Category.fromJson(json)).toList();
        _logger.d("Successfully fetched ${categories.length} categories.");
        
        final List<dynamic> menuItemsJson = jsonDecode(menuItemsResponse.body);
        final List<MenuItem> menuItems = menuItemsJson.map((json) => MenuItem.fromJson(json)).toList();
        _logger.d("Successfully fetched ${menuItems.length} menu items.");

        emit(MenuLoaded(categories: categories, menuItems: menuItems));
      } else {
        _logger.e(
          "Failed to load menu data. Categories Status: ${categoriesResponse.statusCode}, Menu Items Status: ${menuItemsResponse.statusCode}",
        );
        throw Exception('Failed to load menu data');
      }
    } catch (e) {
      _logger.e("Exception in MenuBloc", error: e);
      emit(MenuError(message: e.toString()));
    }
  }
}