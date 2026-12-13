import 'package:flutter/material.dart';

class AppColors {
  static const Color navy = Color(0xFF0F4C5C);
  static const Color primary = Color(0xFF2E8B6E);
  static const Color secondary = Color(0xFF5B9BD5);
  static const Color bgMint = Color(0xFFF2F8F5);
  static const Color sos = Color(0xFFD9534F);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgMint,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          error: AppColors.sos,
        ),
      );
}
