import 'package:flutter/material.dart';

class AppTheme {
  // ================= LIGHT THEME =================
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,

    scaffoldBackgroundColor: const Color(0xFFFFF8F3),

    primaryColor: const Color(0xFFFF6B35),

    colorScheme: const ColorScheme.light(
      primary: Color(0xFFFF6B35),
      secondary: Color(0xFFFFA726),
      background: Color(0xFFFFF8F3),
      surface: Colors.white,
      onBackground: Colors.black,
      onSurface: Colors.black,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      centerTitle: true,
    ),

    cardColor: Colors.white,

    drawerTheme: const DrawerThemeData(
      backgroundColor: Colors.white,
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFFFF6B35),
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.black54,
    ),

    iconTheme: const IconThemeData(color: Colors.black87),

    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: Colors.black87,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: Colors.black54,
      ),
    ),
  );

  // ================= DARK THEME (SOFT) =================
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,

    // ✅ NOT PURE BLACK
    scaffoldBackgroundColor: const Color(0xFF181818),

    primaryColor: const Color(0xFFFF6B35),

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFFF6B35),
      secondary: Color(0xFFFFA726),
      background: Color(0xFF181818),
      surface: Color(0xFF242424),
      onBackground: Color(0xFFEDEDED),
      onSurface: Color(0xFFEDEDED),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF181818),
      foregroundColor: Color(0xFFEDEDED),
      elevation: 0,
      centerTitle: true,
    ),

    cardColor: const Color(0xFF2C2C2C),

    drawerTheme: const DrawerThemeData(
      backgroundColor: Color(0xFF1F1F1F),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFFFF6B35),
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.black54,
    ),

    iconTheme: const IconThemeData(
      color: Color(0xFFEDEDED),
    ),

    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xFFEDEDED),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: Color(0xFFEDEDED),
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: Color(0xFFB0B0B0),
      ),
    ),
  );
}
