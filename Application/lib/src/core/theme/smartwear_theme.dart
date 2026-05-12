import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'smartwear_colors.dart';
import 'smartwear_typography.dart';
import '../design/design_constants.dart';

/// Premium feminine-minimal theme for SmartWear.
/// Light, warm, and elegant — built for a luxury fashion shopping experience.
class SmartWearTheme {
  SmartWearTheme._();

  static ThemeData light() {
    final textTheme = SmartWearTypography.getTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: SmartWearColors.primary,
        onPrimary: Colors.white,
        primaryContainer: SmartWearColors.badgeBg,
        onPrimaryContainer: SmartWearColors.primaryDark,
        secondary: SmartWearColors.accent,
        onSecondary: Colors.white,
        secondaryContainer: SmartWearColors.surface,
        onSecondaryContainer: SmartWearColors.textPrimary,
        tertiary: SmartWearColors.ratingGold,
        onTertiary: Colors.white,
        error: SmartWearColors.error,
        onError: Colors.white,
        surface: SmartWearColors.cardColor,
        onSurface: SmartWearColors.textPrimary,
        onSurfaceVariant: SmartWearColors.textSecondary,
        outline: SmartWearColors.border,
        outlineVariant: SmartWearColors.divider,
        surfaceContainerHighest: SmartWearColors.surface,
      ),
      scaffoldBackgroundColor: SmartWearColors.background,
      cardColor: SmartWearColors.cardColor,
      dividerColor: SmartWearColors.divider,
      textTheme: textTheme,

      // ── AppBar ──
      appBarTheme: AppBarTheme(
        backgroundColor: SmartWearColors.background,
        foregroundColor: SmartWearColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(
          color: SmartWearColors.textPrimary,
          size: 22,
        ),
      ),

      // ── Elevated Button ──
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SmartWearColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: SmartWearTypography.label.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(0, DesignConstants.buttonHeight),
        ),
      ),

      // ── Filled Button ──
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SmartWearColors.primary,
          foregroundColor: Colors.white,
          textStyle: SmartWearTypography.label.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(0, DesignConstants.buttonHeight),
        ),
      ),

      // ── Outlined Button ──
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SmartWearColors.textPrimary,
          side: const BorderSide(color: SmartWearColors.border, width: 1.5),
          textStyle: SmartWearTypography.label.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(0, DesignConstants.buttonHeight),
        ),
      ),

      // ── Text Button ──
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SmartWearColors.primary,
          textStyle: SmartWearTypography.label.copyWith(fontSize: 14),
        ),
      ),

      // ── Card ──
      cardTheme: CardThemeData(
        color: SmartWearColors.cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Chip ──
      chipTheme: ChipThemeData(
        backgroundColor: SmartWearColors.backgroundWarm,
        selectedColor: SmartWearColors.primary,
        labelStyle: SmartWearTypography.label.copyWith(
          fontSize: 13,
          color: SmartWearColors.textBody,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignConstants.chipCornerRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),

      // ── Bottom Sheet ──
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SmartWearColors.cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignConstants.bottomSheetRadius),
          ),
        ),
        showDragHandle: true,
        dragHandleColor: SmartWearColors.divider,
      ),

      // ── Input Decoration ──
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SmartWearColors.backgroundWarm,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignConstants.inputCornerRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignConstants.inputCornerRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignConstants.inputCornerRadius),
          borderSide: const BorderSide(color: SmartWearColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignConstants.inputCornerRadius),
          borderSide: const BorderSide(color: SmartWearColors.error, width: 1),
        ),
        hintStyle: SmartWearTypography.body.copyWith(
          color: SmartWearColors.textCaption,
        ),
        labelStyle: SmartWearTypography.body.copyWith(
          color: SmartWearColors.textSecondary,
        ),
      ),

      // ── Tab Bar ──
      tabBarTheme: TabBarThemeData(
        labelColor: SmartWearColors.primary,
        unselectedLabelColor: SmartWearColors.textSecondary,
        indicatorColor: SmartWearColors.primary,
        labelStyle: SmartWearTypography.label.copyWith(fontSize: 14),
        unselectedLabelStyle: SmartWearTypography.body.copyWith(fontSize: 14),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
      ),

      // ── Icon ──
      iconTheme: const IconThemeData(
        color: SmartWearColors.textPrimary,
        size: 22,
      ),

      // ── Divider ──
      dividerTheme: const DividerThemeData(
        color: SmartWearColors.divider,
        thickness: 1,
        space: 1,
      ),

      // ── Slider ──
      sliderTheme: SliderThemeData(
        activeTrackColor: SmartWearColors.primary,
        inactiveTrackColor: SmartWearColors.divider,
        thumbColor: SmartWearColors.primary,
        overlayColor: SmartWearColors.primary.withValues(alpha: 0.15),
      ),

      // ── Snackbar ──
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SmartWearColors.textPrimary,
        contentTextStyle: SmartWearTypography.body.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
        ),
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),

      // ── Dialog ──
      dialogTheme: DialogThemeData(
        backgroundColor: SmartWearColors.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignConstants.radiusLarge),
        ),
      ),

      // ── Progress Indicator ──
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: SmartWearColors.primary,
        linearTrackColor: SmartWearColors.divider,
      ),
    );
  }

  /// Dark theme — optional warm dark variant.
  /// Currently returns the light theme. Can be extended later.
  static ThemeData dark() => light();
}
