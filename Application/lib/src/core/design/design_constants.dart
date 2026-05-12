import 'package:flutter/material.dart';

/// Design system constants for premium feminine-minimal UI.
/// Consistent spacing, radii, shadows, and animation tokens.
class DesignConstants {
  DesignConstants._();

  // ── Spacing (8pt grid) ──
  static const double spacing2 = 2;
  static const double spacing4 = 4;
  static const double spacing6 = 6;
  static const double spacing8 = 8;
  static const double spacing10 = 10;
  static const double spacing12 = 12;
  static const double spacing14 = 14;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing28 = 28;
  static const double spacing32 = 32;
  static const double spacing40 = 40;
  static const double spacing48 = 48;
  static const double spacing64 = 64;

  // ── Border Radius (22–30px range for premium feel) ──
  static const double radiusSmall = 12;
  static const double radiusMedium = 18;
  static const double radiusLarge = 24;
  static const double radiusXLarge = 30;
  static const double radiusPill = 100;

  // ── Component Specific Radii ──
  static const double cardCornerRadius = 22;
  static const double buttonCornerRadius = 26;
  static const double chipCornerRadius = 20;
  static const double inputCornerRadius = 16;
  static const double navBarCornerRadius = 30;
  static const double bottomSheetRadius = 28;
  static const double imageCornerRadius = 18;

  // ── Typography sizing ──
  static const double fontSizeXSmall = 10;
  static const double fontSizeSmall = 12;
  static const double fontSizeBody = 14;
  static const double fontSizeBodyLarge = 16;
  static const double fontSizeTitle = 18;
  static const double fontSizeHeading = 20;
  static const double fontSizeHeadingLarge = 24;
  static const double fontSizeDisplay = 28;
  static const double fontSizeDisplayLarge = 34;

  // ── Component sizing ──
  static const double buttonHeightSmall = 40;
  static const double buttonHeight = 52;
  static const double buttonHeightLarge = 56;
  static const double navBarHeight = 64;
  static const double searchBarHeight = 52;

  static const double productImageHeight = 220;
  static const double productCardHeight = 300;
  static const double bannerHeight = 180;
  static const double categoryChipHeight = 40;

  // ── Grid layouts ──
  static const int productGridColumns = 2;
  static const double gridSpacing = 14;

  // ── Animation durations ──
  static const Duration animationVeryFast = Duration(milliseconds: 100);
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Duration animationVerySlow = Duration(milliseconds: 800);
  static const Duration pageTransition = Duration(milliseconds: 300);

  // ── Animation curves ──
  static const Curve curveDefault = Curves.easeInOut;
  static const Curve curveSmooth = Curves.easeOutCubic;
  static const Curve curveSharp = Curves.easeInOutCubic;
  static const Curve curveBounce = Curves.easeOutBack;
  static const Curve curveSpring = Curves.elasticOut;
  static const Curve curveFadeIn = Curves.easeIn;

  // ── Soft Shadows (warm-toned) ──
  static const BoxShadow shadowSubtle = BoxShadow(
    color: Color(0x08000000),
    blurRadius: 8,
    offset: Offset(0, 2),
    spreadRadius: 0,
  );

  static const BoxShadow shadowSmall = BoxShadow(
    color: Color(0x0C000000),
    blurRadius: 12,
    offset: Offset(0, 4),
    spreadRadius: 0,
  );

  static const BoxShadow shadowMedium = BoxShadow(
    color: Color(0x10000000),
    blurRadius: 20,
    offset: Offset(0, 6),
    spreadRadius: 0,
  );

  static const BoxShadow shadowLarge = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 28,
    offset: Offset(0, 10),
    spreadRadius: 0,
  );

  // ── Shadow Presets ──
  static const List<BoxShadow> shadowsSubtle = [shadowSubtle];
  static const List<BoxShadow> shadowsSmall = [shadowSmall];
  static const List<BoxShadow> shadowsMedium = [shadowMedium];
  static const List<BoxShadow> shadowsLarge = [shadowLarge];

  static const List<BoxShadow> shadowsCard = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 16,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowsNavBar = [
    BoxShadow(
      color: Color(0x12000000),
      blurRadius: 24,
      offset: Offset(0, -4),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowsButton = [
    BoxShadow(
      color: Color(0x1AF47C4D),
      blurRadius: 16,
      offset: Offset(0, 6),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowsPressed = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 4,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  // ── Page Padding ──
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: 20);
  static const EdgeInsets pagePaddingVertical = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 24,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(16);
}

/// Convenience extensions for common styling patterns.
extension ThemeExtensions on BuildContext {
  TextStyle get bodySmall =>
      Theme.of(this).textTheme.bodySmall ?? const TextStyle();

  TextStyle get labelSmall =>
      Theme.of(this).textTheme.labelSmall ?? const TextStyle();
}
