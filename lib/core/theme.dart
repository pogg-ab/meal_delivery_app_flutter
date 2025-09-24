import 'package:flutter/material.dart';

// Updated custom colors (matching your COLORS from colors.js)
const Color _primaryBrown = Color(
  0xFF4A2C2A,
); // Dark brown for headings, primary
const Color _accentBrown = Color(
  0xFFD4A373,
); // Lighter warm brown for buttons/accents
const Color _cream = Color(0xFFFEFAE0); // Light cream for inputs/cards
const Color _background = Color(0xFFFDFCFB); // Very light background
const Color _white = Color(0xFFFFFFFF);

// Utility colors
const Color _text = Color(0xFF333333);
const Color _textLight = Color(0xFF8A8A8A);
const Color _border = Color(0xFFE5E5E5);
const Color _success = Color(0xFF4CAF50);
const Color _danger = Color(0xFFF44336);

ThemeData appTheme = ThemeData(
  useMaterial3: true,

  primaryColor: _accentBrown,

  colorScheme: ColorScheme.fromSeed(
    seedColor: _accentBrown,
    primary: _accentBrown,
    secondary: _accentBrown,
    surface: _cream,
    background: _background,
    onSurface: _text,
    onPrimary: _white,
    onSecondary: _white,
  ),

  scaffoldBackgroundColor: _background,

  appBarTheme: const AppBarTheme(
    backgroundColor: _accentBrown,
    foregroundColor: _white,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: _white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),

  textTheme: TextTheme(
    headlineLarge: const TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: _accentBrown,
    ),
    headlineMedium: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: _accentBrown,
    ),
    headlineSmall: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: _accentBrown,
    ),
    titleLarge: const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w500,
      color: _accentBrown,
    ),
    titleMedium: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: _accentBrown,
    ),
    titleSmall: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: _text,
    ),
    bodyLarge: const TextStyle(fontSize: 16, color: _text),
    bodyMedium: const TextStyle(fontSize: 14, color: _textLight),
    bodySmall: const TextStyle(fontSize: 12, color: _textLight),
    labelLarge: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: _accentBrown,
    ),
    labelMedium: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: _accentBrown,
    ),
    labelSmall: const TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: _accentBrown,
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _cream,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _accentBrown, width: 1.5),
    ),
    hintStyle: const TextStyle(color: _textLight),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: _white,
      backgroundColor: _accentBrown,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: _accentBrown,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),

  cardTheme: CardThemeData(
    color: _cream,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.all(8),
  ),

  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: _accentBrown,
    selectedItemColor: _white,
    unselectedItemColor: Colors.white70,
    type: BottomNavigationBarType.fixed,
    selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
    unselectedLabelStyle: TextStyle(fontSize: 12),
  ),
);
