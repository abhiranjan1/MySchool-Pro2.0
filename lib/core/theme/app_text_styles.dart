import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography helpers built on Plus Jakarta Sans.
abstract final class AppTextStyles {
  static TextStyle _base({
    required double fontSize,
    required FontWeight fontWeight,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  // ---------------------------------------------------------------------------
  // Display
  // ---------------------------------------------------------------------------

  static TextStyle displayLarge({Color? color}) => _base(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle displayMedium({Color? color}) => _base(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        height: 1.16,
        color: color,
      );

  static TextStyle displaySmall({Color? color}) => _base(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 1.22,
        color: color,
      );

  // ---------------------------------------------------------------------------
  // Headline
  // ---------------------------------------------------------------------------

  static TextStyle headlineLarge({Color? color}) => _base(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: color,
      );

  static TextStyle headlineMedium({Color? color}) => _base(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.29,
        color: color,
      );

  static TextStyle headlineSmall({Color? color}) => _base(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.33,
        color: color,
      );

  // ---------------------------------------------------------------------------
  // Title
  // ---------------------------------------------------------------------------

  static TextStyle titleLarge({Color? color}) => _base(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.27,
        color: color,
      );

  static TextStyle titleMedium({Color? color}) => _base(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.5,
        letterSpacing: 0.15,
        color: color,
      );

  static TextStyle titleSmall({Color? color}) => _base(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.43,
        letterSpacing: 0.1,
        color: color,
      );

  // ---------------------------------------------------------------------------
  // Body
  // ---------------------------------------------------------------------------

  static TextStyle bodyLarge({Color? color}) => _base(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle bodyMedium({Color? color}) => _base(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.43,
        letterSpacing: 0.25,
        color: color,
      );

  static TextStyle bodySmall({Color? color}) => _base(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.33,
        letterSpacing: 0.4,
        color: color,
      );

  // ---------------------------------------------------------------------------
  // Label
  // ---------------------------------------------------------------------------

  static TextStyle labelLarge({Color? color}) => _base(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.43,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelMedium({Color? color}) => _base(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.33,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle labelSmall({Color? color}) => _base(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.45,
        letterSpacing: 0.5,
        color: color,
      );

  // ---------------------------------------------------------------------------
  // Context-aware helpers
  // ---------------------------------------------------------------------------

  /// Returns the full Material 3 text theme for the given [brightness].
  static TextTheme textTheme(Brightness brightness) {
    final onSurface = brightness == Brightness.light
        ? AppColors.lightOnSurface
        : AppColors.darkOnSurface;
    final onSurfaceVariant = brightness == Brightness.light
        ? AppColors.lightOnSurfaceVariant
        : AppColors.darkOnSurfaceVariant;

    return TextTheme(
      displayLarge: displayLarge(color: onSurface),
      displayMedium: displayMedium(color: onSurface),
      displaySmall: displaySmall(color: onSurface),
      headlineLarge: headlineLarge(color: onSurface),
      headlineMedium: headlineMedium(color: onSurface),
      headlineSmall: headlineSmall(color: onSurface),
      titleLarge: titleLarge(color: onSurface),
      titleMedium: titleMedium(color: onSurface),
      titleSmall: titleSmall(color: onSurface),
      bodyLarge: bodyLarge(color: onSurface),
      bodyMedium: bodyMedium(color: onSurface),
      bodySmall: bodySmall(color: onSurfaceVariant),
      labelLarge: labelLarge(color: onSurface),
      labelMedium: labelMedium(color: onSurfaceVariant),
      labelSmall: labelSmall(color: onSurfaceVariant),
    );
  }
}
