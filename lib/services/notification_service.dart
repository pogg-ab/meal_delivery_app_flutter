import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Callback type for when a notification is received while the app is in the foreground
typedef NotificationCallback = void Function(RemoteMessage message);

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final _logger = Logger(printer: PrettyPrinter(methodCount: 1));

  // Base URL for your notification microservice
  final String _baseUrl = "http://72.60.90.233:8002";

  /// Initializes the notification service, requests permissions, and sets up listeners.
  Future<void> initialize(NotificationCallback onForegroundMessage) async {
    _logger.i("--- Initializing Notification Service ---");

    // 1. Request permissions for iOS and web
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      _logger.i('✅ User granted notification permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      _logger.w('User granted provisional permission');
    } else {
      _logger.e('⛔ User declined or has not accepted permission');
    }

    // 2. Set up listeners for incoming messages
    _setupListeners(onForegroundMessage);
  }

  /// Retrieves the unique FCM device token and registers it with the backend.
  Future<void> registerDeviceToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUserJson = prefs.getString('currentUser');
      final accessToken = prefs.getString('accessToken');

      if (currentUserJson == null || accessToken == null) {
        _logger.w("User or token not found. Skipping device registration.");
        return;
      }
      
      final currentUser = jsonDecode(currentUserJson);
      
      // --- THIS IS THE FIX ---
      // The user object from /users/me uses the key 'user_id', not 'id'.
      final userId = currentUser['user_id'];
      // --- END OF FIX ---

      // Get the FCM token
      final fcmToken = await _firebaseMessaging.getToken();
      if (fcmToken == null) {
        _logger.e("Failed to get FCM token.");
        return;
      }

      _logger.i("📱 Got FCM Token: $fcmToken");

      // Determine the platform
      final platform = Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'web');

      // Prepare the request body for your API
      final body = jsonEncode({
        'userId': userId,
        'deviceToken': fcmToken,
        'platform': platform,
      });

      // Send the token to your backend
      _logger.i("📞 Registering token with backend for user: $userId");
      final response = await http.post(
        Uri.parse("$_baseUrl/notifications/register-token"),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $accessToken',
        },
        body: body,
      );

      if (response.statusCode == 201) {
        _logger.i("✅ Token successfully registered with backend.");
      } else {
        _logger.e(
          "🔥 Failed to register token. Status: ${response.statusCode}, Body: ${response.body}",
        );
      }
    } catch (e, stackTrace) {
      _logger.e(
        "An error occurred during device token registration.",
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Sets up listeners for handling messages in different app states.
  void _setupListeners(NotificationCallback onForegroundMessage) {
    // 1. For messages that arrive when the app is in the foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _logger.i("🔔 Foreground message received!");
      _logger.d("Data: ${message.data}");
      
      if (message.notification != null) {
        _logger.d(
          'Message also contained a notification: ${message.notification!.title}',
        );
      }
      
      onForegroundMessage(message);
    });

    // 2. For messages that are tapped and open the app from a terminated state
    _firebaseMessaging.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        _logger.i("📱 App opened from terminated state by notification!");
        // Future navigation logic goes here
      }
    });

    // 3. For messages that are tapped and open the app from a background state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _logger.i("📱 App opened from background state by notification!");
      // Future navigation logic goes here
    });

    _logger.i("🎧 Notification listeners are set up.");
  }
}