import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final dark = _buildDark();

  static ThemeData _buildDark() {
    final colors = ColorScheme.fromSeed(
      seedColor: AppColors.focus,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.focus,
      onPrimary: AppColors.onFocus,
      primaryContainer: AppColors.darkSelection,
      onPrimaryContainer: AppColors.onDarkSelection,
      secondaryContainer: AppColors.darkSelection,
      onSecondaryContainer: AppColors.onDarkSelection,
      surface: AppColors.darkSurface,
      surfaceContainerLowest: AppColors.darkSurface,
      surfaceContainerLow: AppColors.darkSurfaceLow,
      surfaceContainer: AppColors.darkSurfaceLow,
      surfaceContainerHigh: AppColors.darkSurfaceRaised,
      surfaceContainerHighest: AppColors.darkSurfaceHighest,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkMutedText,
      outlineVariant: AppColors.darkOutline,
    );
    return ThemeData(
      colorScheme: colors,
      useMaterial3: true,
      datePickerTheme: DatePickerThemeData(
        dividerColor: colors.outlineVariant,
        todayBorder: BorderSide(color: colors.primary),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : Colors.transparent,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: colors.secondaryContainer,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: AppColors.focus,
          foregroundColor: AppColors.onFocus,
        ),
      ),
    );
  }
}
