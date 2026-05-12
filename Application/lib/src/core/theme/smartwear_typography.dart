import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'smartwear_colors.dart';

/// Premium typography system using Poppins (headings) and DM Sans (body).
/// Designed for a feminine-minimal fashion aesthetic with clear hierarchy.
class SmartWearTypography {
  SmartWearTypography._();

  /// Headings — Poppins, bold, for titles and section headers
  static final headings = GoogleFonts.poppins(
    fontWeight: FontWeight.w700,
    color: SmartWearColors.textPrimary,
  );

  /// Body — DM Sans, clean and readable for descriptions
  static final body = GoogleFonts.dmSans(
    color: SmartWearColors.textBody,
  );

  /// Price — DM Sans bold, for pricing and numeric data
  static final price = GoogleFonts.dmSans(
    fontWeight: FontWeight.w700,
    color: SmartWearColors.textPrimary,
  );

  /// Caption — DM Sans light, for secondary information
  static final caption = GoogleFonts.dmSans(
    fontWeight: FontWeight.w400,
    color: SmartWearColors.textSecondary,
  );

  /// Label — Poppins medium, for buttons and chips
  static final label = GoogleFonts.poppins(
    fontWeight: FontWeight.w500,
    color: SmartWearColors.textPrimary,
  );

  /// Full text theme for Material 3 integration
  static TextTheme getTextTheme() {
    return TextTheme(
      // Display — large hero text
      displayLarge: headings.copyWith(fontSize: 40, letterSpacing: -0.5),
      displayMedium: headings.copyWith(fontSize: 34, letterSpacing: -0.3),
      displaySmall: headings.copyWith(fontSize: 28),

      // Headlines — section headers
      headlineLarge: headings.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
      headlineMedium: headings.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
      headlineSmall: headings.copyWith(fontSize: 18, fontWeight: FontWeight.w600),

      // Titles — card titles, app bars
      titleLarge: headings.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      titleMedium: headings.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: headings.copyWith(fontSize: 14, fontWeight: FontWeight.w500),

      // Labels — buttons, chips, tags
      labelLarge: label.copyWith(fontSize: 14),
      labelMedium: label.copyWith(fontSize: 12),
      labelSmall: label.copyWith(fontSize: 11),

      // Body — paragraphs, descriptions
      bodyLarge: body.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: body.copyWith(fontSize: 14, height: 1.4),
      bodySmall: body.copyWith(fontSize: 12, height: 1.3, color: SmartWearColors.textSecondary),
    );
  }
}
