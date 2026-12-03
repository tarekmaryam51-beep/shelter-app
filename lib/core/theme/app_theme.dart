import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Light and dark themes. The typography scale and colour roles are
/// defined only here, so every screen stays consistent.
abstract final class AppTheme {
  static const String fontFamily = 'Poppins';

  /// Typography scale from the design system (Poppins everywhere).
  static TextTheme _textTheme(Color main, Color secondary) => TextTheme(
        // H1 / Page title — 28 SemiBold
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: main),
        // H2 / Section title — 22 SemiBold
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: main),
        // H3 / Card title — 18 Medium
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: main),
        // Body — 16 Regular
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: main),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: main),
        // Button / Label — 14 SemiBold
        labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: main),
        // Caption / Helper — 12 Regular
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: secondary),
        // Big brand title on the splash screen
        displaySmall: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
      ).apply(fontFamily: fontFamily);

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.softPeach,
    onPrimaryContainer: AppColors.textMain,
    secondary: AppColors.navigation,
    onSecondary: AppColors.white,
    tertiary: AppColors.warmBrown,
    onTertiary: AppColors.white,
    error: AppColors.error,
    onError: AppColors.white,
    surface: AppColors.background,
    onSurface: AppColors.textMain,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerHighest: AppColors.white,
    outline: AppColors.mutedGray,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.darkCard,
    onPrimaryContainer: AppColors.darkText,
    secondary: AppColors.sage,
    onSecondary: AppColors.deepGreen,
    tertiary: AppColors.softPeach,
    onTertiary: AppColors.textMain,
    error: AppColors.mutedCoral,
    onError: AppColors.textMain,
    surface: AppColors.darkBackground,
    onSurface: AppColors.darkText,
    onSurfaceVariant: AppColors.neutralRose,
    surfaceContainerHighest: AppColors.darkSurface,
    outline: AppColors.textSecondary,
  );

  static ThemeData get light => _build(_lightScheme, AppColors.textMain, AppColors.textSecondary);
  static ThemeData get dark => _build(_darkScheme, AppColors.darkText, AppColors.neutralRose);

  /// Clock and battery colours: dark on the light theme, light on the dark one.
  static SystemUiOverlayStyle systemBars(Brightness theme) => SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme == Brightness.light ? Brightness.dark : Brightness.light, // Android
        statusBarBrightness: theme, // iOS
      );

  static ThemeData _build(ColorScheme scheme, Color main, Color secondary) {
    final textTheme = _textTheme(main, secondary);
    final radius = BorderRadius.circular(AppSpacing.radiusLg);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: systemBars(scheme.brightness),
        titleTextStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(borderRadius: radius),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          side: BorderSide(color: scheme.primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: secondary),
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.outline)),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.outline)),
        focusedBorder:
            OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder:
            OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error, width: 1.5)),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
      ),
      cardTheme: CardThemeData(
        color: scheme.primaryContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline.withAlpha(100)),
      chipTheme: ChipThemeData(
        labelStyle: textTheme.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.secondary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSecondary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.bodySmall?.copyWith(
            color: states.contains(WidgetState.selected) ? scheme.primary : secondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? scheme.primary : secondary,
          ),
        ),
      ),
    );
  }
}
