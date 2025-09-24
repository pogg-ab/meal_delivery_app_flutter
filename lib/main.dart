import 'package:flutter/material.dart';
import 'package:meal_ordering_app/app.dart'; // We'll create this next

void main() {
  // Ensure Flutter bindings are initialized (important for plugins)
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Initialize any services or dependencies here if not done in app.dart
  // e.g., await Firebase.initializeApp();

  runApp(const MyApp());
}
