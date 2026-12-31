import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF06A79B);
  static const Color primaryDark = Color(0xFF04786F);
  static const Color background = Color(0xFFF7F9F9);
  static const Color surface = Colors.white;
  static const Color chatBackground = Color(0xFFD9E3DC);
  static const Color textPrimary = Color(0xFF111B1E);
  static const Color textSecondary = Color(0xFF667781);
  static const Color sentBubble = Color(0xFFD7F7C4);
  static const Color incomingBubble = Color(0xFFFFFFFF);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: primary, primary: primary);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: const Color(0xFFE6F4F3),
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF1F2D2B),
        contentTextStyle: TextStyle(color: Colors.white),
      ),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme.copyWith(
        surface: const Color(0xFF111B1E),
        background: const Color(0xFF111B1E),
      ),
      scaffoldBackgroundColor: const Color(0xFF111B1E),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111B1E),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xFF111B1E),
        indicatorColor: Color(0xFF1F3B38),
        selectedItemColor: primary,
        unselectedItemColor: Color(0xFF667781),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF2D3D3D),
        contentTextStyle: TextStyle(color: Colors.white),
      ),
    );
  }
}
