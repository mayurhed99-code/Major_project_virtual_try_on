import 'package:flutter/material.dart';

import 'smartwear_colors.dart';
import 'smartwear_typography.dart';

class SmartWearTheme {
  static ThemeData dark() {
    final textTheme = SmartWearTypography.getTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: SmartWearColors.primary,
        onPrimary: SmartWearColors.textPrimary,
        secondary: SmartWearColors.secondary,
        onSecondary: SmartWearColors.primary,
        tertiary: SmartWearColors.accent,
        onTertiary: SmartWearColors.textPrimary,
        surface: SmartWearColors.surface,
        onSurface: SmartWearColors.textPrimary,
        surfaceContainerHighest: SmartWearColors.cardColor,
        onSurfaceVariant: SmartWearColors.textSecondary,
        outline: SmartWearColors.divider,
      ),
      scaffoldBackgroundColor: SmartWearColors.background,
      cardColor: SmartWearColors.cardColor,
      dividerColor: SmartWearColors.divider,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: SmartWearColors.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: SmartWearColors.textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SmartWearColors.secondary,
          foregroundColor: SmartWearColors.primary,
          elevation: 0,
          textStyle: SmartWearTypography.headings.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SmartWearColors.secondary,
          foregroundColor: SmartWearColors.primary,
          textStyle: SmartWearTypography.headings.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SmartWearColors.textPrimary,
          side: const BorderSide(color: SmartWearColors.divider, width: 0.5),
          textStyle: SmartWearTypography.headings.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SmartWearColors.textPrimary,
          textStyle: SmartWearTypography.headings.copyWith(fontSize: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: SmartWearColors.cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SmartWearColors.divider, width: 0.5),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SmartWearColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SmartWearColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: SmartWearColors.secondary, width: 1),
        ),
        hintStyle: SmartWearTypography.body.copyWith(
          color: SmartWearColors.textSecondary,
        ),
      ),
      iconTheme: const IconThemeData(
        color: SmartWearColors.textPrimary,
        weight: 300, // Light weight if supported by the icon font
      ),
      dividerTheme: const DividerThemeData(
        color: SmartWearColors.divider,
        thickness: 0.5,
        space: 1,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: SmartWearColors.secondary,
        inactiveTrackColor: SmartWearColors.divider,
        thumbColor: SmartWearColors.secondary,
        overlayColor: SmartWearColors.secondary.withValues(alpha: 0.2),
      ),
    );
  }
}
