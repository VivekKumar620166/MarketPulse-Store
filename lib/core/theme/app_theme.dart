import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class StoreTheme {
  StoreTheme._();

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bgDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryIndigo,
          secondary: AppColors.accentEmerald,
          surface: AppColors.surfaceCard,
          error: AppColors.dangerRed,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bgDark,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
      );
}
