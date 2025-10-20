import 'package:flutter/material.dart';
import 'package:meal_ordering_app/app.dart';

// --- NEW: Import the Firebase Core library ---
import 'package:firebase_core/firebase_core.dart';
// --- NEW: Import the auto-generated Firebase options file ---
import 'firebase_options.dart';


// --- NEW: The main function is now async ---
Future<void> main() async {
  // Ensure Flutter bindings are initialized (important for plugins)
  WidgetsFlutterBinding.ensureInitialized();

  // --- NEW: Initialize Firebase for the current platform (Android, iOS, etc.) ---
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
   
  runApp(const MyApp());
}