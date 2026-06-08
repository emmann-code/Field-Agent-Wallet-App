import 'package:flutter/material.dart';
import 'package:ucardpay/config/themes/theme.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return buildAppTheme();
  }

  static ThemeData get darkTheme {
    final base = buildAppTheme();
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0A0A),
      colorScheme: ColorScheme.fromSeed(
        seedColor: kPurple,
        brightness: Brightness.dark,
        primary: kPurple,
        secondary: kTeal,
        error: kRed,
        surface: const Color(0xFF121212),
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(color: Colors.white),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: const Color(0xFF1E1E1E),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: const Color(0xFF1E1E1E),
      ),
    );
  }
}
