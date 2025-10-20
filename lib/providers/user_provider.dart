import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  final Logger _logger = Logger(printer: PrettyPrinter(methodCount: 1));
  UserModel? _currentUser;
  bool _isLoading = false;

  final NotificationService _notificationService = NotificationService();

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  // --- MODIFIED: The constructor now kicks off a full initialization ---
  UserProvider() {
    _initializeUserSession();
  }

  // --- NEW: A robust initialization method that runs on app start ---
  Future<void> _initializeUserSession() async {
    _logger.i("Initializing user session...");
    // First, try to load the user from the phone's storage
    await _loadUserFromStorage();
    
    // If a user was successfully loaded from storage, they are logged in.
    if (isLoggedIn) {
      _logger.i("User loaded from storage. Now registering device for notifications.");
      // This is the crucial step: register the token right after loading the user.
      await _notificationService.registerDeviceToken();
    }
  }

  Future<bool> fetchAndSetUser() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString('accessToken');

    if (accessToken == null) {
      _logger.w("Cannot fetch user: No access token found.");
      return false;
    }

    _isLoading = true;
    notifyListeners();

    _logger.i("Attempting to fetch user profile from /users/me");
    try {
      final response = await http.get(
        Uri.parse("http://72.60.90.233:8000/users/me"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      _logger.d(
        "GET /users/me Response - Status: ${response.statusCode}, Body: ${response.body}",
      );

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        _currentUser = UserModel.fromJson(userData);
        await prefs.setString('currentUser', userModelToJson(_currentUser!));
        _logger.i(
          "✅ User '${_currentUser!.username}' fetched and stored successfully.",
        );

        // We still keep this call here for the active login flow
        _logger.i("User fetched from network, proceeding to register device for notifications.");
        await _notificationService.registerDeviceToken();

        return true;
      } else {
        _logger.e(
          "Failed to fetch user. Server returned status ${response.statusCode}",
        );
        return false;
      }
    } catch (e) {
      _logger.e("Exception during fetchAndSetUser", error: e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadUserFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('currentUser');
    if (userJson != null) {
      _currentUser = userModelFromJson(userJson);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');

    if (refreshToken != null) {
      _logger.i("Attempting to revoke refresh token on the server.");
      try {
        final response = await http.post(
          Uri.parse("http://72.60.90.233:8000/auth/logout"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refreshToken': refreshToken}),
        );
        if (response.statusCode == 200 || response.statusCode == 204) {
          _logger.i("✅ Refresh token successfully revoked on the server.");
        } else {
          _logger.w(
            "Failed to revoke refresh token. Status: ${response.statusCode}, Body: ${response.body}",
          );
        }
      } catch (e) {
        _logger.e("An error occurred during the server-side logout.", error: e);
      }
    } else {
      _logger.w("No refresh token found to revoke.");
    }

    _currentUser = null;
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
    await prefs.remove('currentUser');
    _logger.i(
      "User logged out. All local credentials and data have been cleared.",
    );
    
    notifyListeners();
  }
}