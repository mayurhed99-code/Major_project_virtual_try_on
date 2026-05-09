import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'smartwear_colors.dart';

class SmartWearTypography {
  static final headings = GoogleFonts.syne(
    fontWeight: FontWeight.w700,
    color: SmartWearColors.textPrimary,
  );

  static final body = GoogleFonts.dmSans(
    color: SmartWearColors.textPrimary,
  );

  static final price = GoogleFonts.spaceMono(
    color: SmartWearColors.secondary,
  );

  static final data = GoogleFonts.spaceMono(
    color: SmartWearColors.textPrimary,
  );

  static TextTheme getTextTheme() {
    return TextTheme(
      displayLarge: headings.copyWith(fontSize: 57),
      displayMedium: headings.copyWith(fontSize: 45),
      displaySmall: headings.copyWith(fontSize: 36),
      headlineLarge: headings.copyWith(fontSize: 32),
      headlineMedium: headings.copyWith(fontSize: 28),
      headlineSmall: headings.copyWith(fontSize: 24),
      titleLarge: headings.copyWith(fontSize: 22),
      titleMedium: headings.copyWith(fontSize: 16),
      titleSmall: headings.copyWith(fontSize: 14),
      labelLarge: body.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
      labelMedium: body.copyWith(fontSize: 12, fontWeight: FontWeight.w500),
      labelSmall: body.copyWith(fontSize: 11, fontWeight: FontWeight.w500),
      bodyLarge: body.copyWith(fontSize: 16),
      bodyMedium: body.copyWith(fontSize: 14),
      bodySmall: body.copyWith(fontSize: 12),
    );
  }
}
