import 'package:flutter/material.dart';

/// Premium feminine-minimal color palette for SmartWear.
/// Warm neutrals with soft peach accents — inspired by luxury fashion brands.
class SmartWearColors {
  SmartWearColors._();

  // ── Primary Brand ──
  static const primary = Color(0xFFF47C4D);       // Soft Peach — main CTA
  static const primaryLight = Color(0xFFF9A07E);   // Light peach — hover/pressed
  static const primaryDark = Color(0xFFE06438);     // Deeper peach — active states

  // ── Backgrounds ──
  static const background = Color(0xFFFFFDFB);     // Off White — page bg
  static const backgroundWarm = Color(0xFFF7F3EF); // Warm Beige — section bg
  static const surface = Color(0xFFF3ECE7);         // Light Cream — cards alt
  static const cardColor = Color(0xFFFFFFFF);       // Pure White — card bg

  // ── Text ──
  static const textPrimary = Color(0xFF1A1A1A);    // Near black — headings
  static const textSecondary = Color(0xFFA8A8A8);  // Soft Gray — labels
  static const textBody = Color(0xFF4A4A4A);        // Warm dark gray — body text
  static const textCaption = Color(0xFFBFBFBF);     // Light gray — captions

  // ── Accents ──
  static const accent = Color(0xFFE8837C);          // Soft Rose — secondary accent
  static const wishlistRed = Color(0xFFE85D5D);     // Wishlist heart filled
  static const ratingGold = Color(0xFFF5C653);      // Star rating gold
  static const success = Color(0xFF4CAF50);         // Order success green
  static const warning = Color(0xFFFFA726);         // Warning orange
  static const error = Color(0xFFEF5350);           // Error red

  // ── UI Elements ──
  static const divider = Color(0xFFF0EBE6);        // Warm divider
  static const border = Color(0xFFE8E2DC);          // Soft border
  static const shimmerBase = Color(0xFFF3ECE7);     // Shimmer base
  static const shimmerHighlight = Color(0xFFFAF7F4); // Shimmer highlight
  static const iconDefault = Color(0xFF8C8C8C);     // Default icon color
  static const badgeBg = Color(0xFFFEEDE6);         // Badge background (peach tint)

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFF47C4D), Color(0xFFF9A07E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFFF7F3EF), Color(0xFFFFFDFB)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient storyBorderGradient = LinearGradient(
    colors: [Color(0xFFF47C4D), Color(0xFFE8837C), Color(0xFFF9A07E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
