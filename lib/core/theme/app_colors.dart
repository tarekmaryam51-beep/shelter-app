import 'package:flutter/material.dart';

/// The Shelter colour palette from the Phase 1 design system.
/// Screens never use these directly: they read colours from
/// `Theme.of(context).colorScheme` (see app_theme.dart).
/// Only the status colours below are read directly, through [StatusBadge].
abstract final class AppColors {
  // Core brand colours
  static const Color primary = Color(0xFFE87845); // Primary CTA (orange)
  static const Color navigation = Color(0xFF355548); // Headers, active tabs
  static const Color deepGreen = Color(0xFF2F4D41);
  static const Color background = Color(0xFFFFF8F0); // Main app background
  static const Color warmBrown = Color(0xFFA16331);
  static const Color earthAccent = Color(0xFFA97854);

  // Text
  static const Color textMain = Color(0xFF292B2D);
  static const Color textSecondary = Color(0xFF545454);
  static const Color mutedGray = Color(0xFFA6A6A6); // Disabled / helper text

  // Surfaces & accents
  static const Color softPeach = Color(0xFFFFE0C8); // Highlighted card surface
  static const Color softRose = Color(0xFFE0ADA6);
  static const Color mutedCoral = Color(0xFFDB9C94);
  static const Color neutralRose = Color(0xFFCCAA9E);
  static const Color sage = Color(0xFF86B499);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // States
  static const Color error = Color(0xFFC6302C);
  static const Color success = Color(0xFF90DE6F);

  // Request status colours
  static const Color pending = Color(0xFFE0ADA6);
  static const Color approved = Color(0xFF90DE6F);
  static const Color inProgress = Color(0xFF86B499);
  static const Color rejected = Color(0xFFC6302C);

  // Dark theme surfaces
  static const Color darkBackground = Color(0xFF1C1F1E);
  static const Color darkSurface = Color(0xFF26302C);
  static const Color darkCard = Color(0xFF3A3029);
  static const Color darkText = Color(0xFFF3EDE6);
}
