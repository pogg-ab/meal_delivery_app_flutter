// lib/providers/user_provider.dart (Fully Updated with Secure Logout)

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart'; // Adjust import path if needed

class UserProvider with ChangeNotifier {
  final Logger _logger = Logger(printer: PrettyPrinter(methodCount: 1));
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  UserProvider() {
    _loadUserFromStorage();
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
      _logger.i(
        "Loaded user '${_currentUser!.username}' from persistent storage.",
      );
      notifyListeners();
    }
  }

  // ✅ --- THIS IS THE UPDATED LOGOUT METHOD ---
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');

    // 1. Tell the server to invalidate the refresh token (server-side logout)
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

    // 2. Always clear local data and state (client-side logout)
    _currentUser = null;
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
    await prefs.remove('currentUser');
    _logger.i(
      "User logged out. All local credentials and data have been cleared.",
    );

    // 3. Notify all listeners that the user state has changed
    notifyListeners();
  }
}
