import 'package:flutter/material.dart';

/// Design system constants for Myntra-inspired UI
class DesignConstants {
  // Spacing (8pt grid system)
  static const double spacing4 = 4;
  static const double spacing6 = 6;
  static const double spacing8 = 8;
  static const double spacing12 = 12;
  static const double spacing14 = 14;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing28 = 28;
  static const double spacing32 = 32;

  // Border Radius
  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 16;
  static const double radiusPill = 24;

  // Card & Elevation
  static const double cardCornerRadius = 12;
  static const double buttonCornerRadius = 8;

  // Typography sizing
  static const double fontSizeXSmall = 11;
  static const double fontSizeSmall = 12;
  static const double fontSizeBody = 13;
  static const double fontSizeBodyLarge = 14;
  static const double fontSizeTitle = 16;
  static const double fontSizeHeading = 18;
  static const double fontSizeHeadingLarge = 20;
  static const double fontSizeDisplay = 24;

  // Component sizing
  static const double buttonHeightSmall = 36;
  static const double buttonHeight = 48;
  static const double buttonHeightLarge = 56;

  static const double productImageHeight = 240;
  static const double productCardHeight = 280;

  // Grid layouts
  static const int productGridColumns = 2;
  static const double gridSpacing = 8;

  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 180);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Duration animationVeryFast = Duration(milliseconds: 100);

  // Animation curves
  static const Curve curveDefault = Curves.easeInOut;
  static const Curve curveBounce = Curves.elasticOut;
  static const Curve curveSmooth = Curves.easeOutCubic;
  static const Curve curveSharp = Curves.easeInOutCubic;

  // Shadow definitions
  static const BoxShadow shadowSubtle = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 4,
    offset: Offset(0, 2),
  );

  static const BoxShadow shadowSmall = BoxShadow(
    color: Color(0x12000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  );

  static const BoxShadow shadowMedium = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 12,
    offset: Offset(0, 4),
  );

  static const List<BoxShadow> shadowsSubtle = [shadowSubtle];
  static const List<BoxShadow> shadowsSmall = [shadowSmall];
  static const List<BoxShadow> shadowsMedium = [shadowMedium];

  static const List<BoxShadow> shadowsLarge = [
    BoxShadow(
      color: Colors.black12,
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> shadowsInteractive = [
    BoxShadow(
      color: Color(0x26000000),
      blurRadius: 12,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> shadowsPressed = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
}

/// Extensions for common styling patterns
extension ThemeExtensions on BuildContext {
  TextStyle get bodySmall =>
      Theme.of(this).textTheme.bodyMedium?.copyWith(
        fontSize: DesignConstants.fontSizeSmall,
      ) ??
      const TextStyle();

  TextStyle get labelSmall =>
      Theme.of(this).textTheme.labelLarge?.copyWith(
        fontSize: DesignConstants.fontSizeSmall,
      ) ??
      const TextStyle();
}
