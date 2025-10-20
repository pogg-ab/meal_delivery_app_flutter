import 'package:flutter/material.dart';

// ✅ UPDATED: The color palette is now simplified to your primary brown and white.
const Color _primaryBrown = Color(0xFF4A2C2A); // Dark brown for headings, primary
// const Color _accentBrown = Color(0xFFD4A373); // No longer used
// const Color _cream = Color(0xFFFEFAE0); // No longer used
const Color _background = Color(0xFFFFFFFF); // ✅ UPDATED: Now pure white
const Color _white = Color(0xFFFFFFFF);

// Utility colors (unchanged)
const Color _text = Color(0xFF333333);
const Color _textLight = Color(0xFF8A8A8A);
const Color _border = Color(0xFFE5E5E5);
const Color _success = Color(0xFF4CAF50);
const Color _danger = Color(0xFFF44336);

ThemeData appTheme = ThemeData(
  useMaterial3: true,

  primaryColor: _primaryBrown, // ✅ UPDATED: Now dark brown

  colorScheme: ColorScheme.fromSeed(
    seedColor: _primaryBrown, // ✅ UPDATED
    primary: _primaryBrown,   // ✅ UPDATED
    secondary: _primaryBrown, // ✅ UPDATED
    surface: _white,          // ✅ UPDATED: Was _cream
    background: _background,
    onSurface: _text,
    onPrimary: _white,
    onSecondary: _white,
  ),

  scaffoldBackgroundColor: _background,

  appBarTheme: const AppBarTheme(
    backgroundColor: _primaryBrown, // ✅ UPDATED: Was _accentBrown
    foregroundColor: _white,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: _white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),

  textTheme: const TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: _primaryBrown), // ✅ UPDATED
    headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _primaryBrown), // ✅ UPDATED
    headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryBrown), // ✅ UPDATED
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: _primaryBrown), // ✅ UPDATED
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: _primaryBrown), // ✅ UPDATED
    titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: _text),
    bodyLarge: TextStyle(fontSize: 16, color: _text),
    bodyMedium: TextStyle(fontSize: 14, color: _textLight),
    bodySmall: TextStyle(fontSize: 12, color: _textLight),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: _primaryBrown), // ✅ UPDATED
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _primaryBrown), // ✅ UPDATED
    labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: _primaryBrown), // ✅ UPDATED
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _white, // ✅ UPDATED: Was _cream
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
      borderSide: const BorderSide(color: _primaryBrown, width: 1.5), // ✅ UPDATED
    ),
    hintStyle: const TextStyle(color: _textLight),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: _white,
      backgroundColor: _primaryBrown, // ✅ UPDATED
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: _primaryBrown, // ✅ UPDATED
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),
  cardTheme: CardThemeData(
    color: _white,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.all(8),
  ),

  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: _primaryBrown, // ✅ UPDATED
    selectedItemColor: _white,
    unselectedItemColor: Colors.white70,
    type: BottomNavigationBarType.fixed,
    selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
    unselectedLabelStyle: TextStyle(fontSize: 12),
  ),
);
