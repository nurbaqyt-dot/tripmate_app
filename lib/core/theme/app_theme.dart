import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static const String _displayFont = 'BricolageGrotesque';
  static const String _textFont = 'InstrumentSans';

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: Brightness.light,
      primary: AppColors.brand,
      onPrimary: AppColors.imageForeground,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.error,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffold: AppColors.background,
      display: AppColors.textPrimary,
      body: AppColors.textSecondary,
      border: AppColors.border,
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.darkBrand,
      brightness: Brightness.dark,
      primary: AppColors.darkBrand,
      onPrimary: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      error: AppColors.error,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffold: AppColors.darkBackground,
      display: AppColors.darkTextPrimary,
      body: AppColors.darkTextSecondary,
      border: AppColors.darkBorder,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffold,
    required Color display,
    required Color body,
    required Color border,
  }) {
    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: _displayFont,
        fontSize: 40,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
        color: display,
      ),
      headlineLarge: TextStyle(
        fontFamily: _displayFont,
        fontSize: 28,
        height: 1.14,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: display,
      ),
      titleLarge: TextStyle(
        fontFamily: _displayFont,
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        color: display,
      ),
      titleMedium: TextStyle(
        fontFamily: _textFont,
        fontSize: 16,
        height: 1.375,
        fontWeight: FontWeight.w600,
        color: display,
      ),
      bodyLarge: TextStyle(
        fontFamily: _textFont,
        fontSize: 15,
        height: 1.47,
        color: body,
      ),
      bodyMedium: TextStyle(
        fontFamily: _textFont,
        fontSize: 13,
        height: 1.38,
        color: body,
      ),
      labelLarge: TextStyle(
        fontFamily: _textFont,
        fontSize: 13,
        height: 1.38,
        fontWeight: FontWeight.w600,
        color: display,
      ),
      labelMedium: TextStyle(
        fontFamily: _textFont,
        fontSize: 12,
        height: 1.33,
        fontWeight: FontWeight.w500,
        color: body,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      fontFamily: _textFont,
      dividerColor: border,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: display,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      iconTheme: IconThemeData(color: display, size: 22),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
        shape: const StadiumBorder(),
      ),
    );
  }
}
