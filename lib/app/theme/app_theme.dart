import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get light => of(Brightness.light);

  static ThemeData get dark => of(Brightness.dark);

  static ThemeData of(Brightness brightness) {
    AppColors.useBrightness(brightness);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      surface: AppColors.background,
      onSurface: AppColors.dark,
    );

    OutlineInputBorder border(Color color, [double width = 0.75]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: colorScheme,
      textTheme: TextTheme(
        headlineSmall: AppTextStyles.heading,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.buttonLarge,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.dark,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 10,
        ),
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray),
        border: border(AppColors.lightGray),
        enabledBorder: border(AppColors.lightGray),
        disabledBorder: border(AppColors.lightGray),
        focusedBorder: border(AppColors.primary, 1.2),
        errorBorder: border(colorScheme.error),
        focusedErrorBorder: border(colorScheme.error, 1.2),
      ),
    );
  }
}
