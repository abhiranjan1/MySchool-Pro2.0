import 'package:flutter/material.dart';

/// EduConnect color palette — Material 3 inspired teal / navy / amber scheme.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Brand anchors
  // ---------------------------------------------------------------------------

  static const Color primary = Color(0xFF0D9488);
  static const Color primaryDark = Color(0xFF0F766E);
  static const Color primaryLight = Color(0xFF14B8A6);

  static const Color secondary = Color(0xFF1E3A5F);
  static const Color secondaryDark = Color(0xFF152A45);
  static const Color secondaryLight = Color(0xFF2D4A6F);

  static const Color accent = Color(0xFFF59E0B);
  static const Color accentDark = Color(0xFFD97706);
  static const Color accentLight = Color(0xFFFBBF24);

  // ---------------------------------------------------------------------------
  // Semantic
  // ---------------------------------------------------------------------------

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ---------------------------------------------------------------------------
  // Light theme surfaces
  // ---------------------------------------------------------------------------

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightOnBackground = Color(0xFF0F172A);
  static const Color lightOnSurface = Color(0xFF1E293B);
  static const Color lightOnSurfaceVariant = Color(0xFF64748B);
  static const Color lightOutline = Color(0xFFCBD5E1);
  static const Color lightDivider = Color(0xFFE2E8F0);

  /// Subtle gradient used on auth and dashboard backgrounds (light).
  static const List<Color> lightGradient = [
    Color(0xFFE0F2F1),
    Color(0xFFF8FAFC),
    Color(0xFFFFF7ED),
  ];

  // ---------------------------------------------------------------------------
  // Dark theme surfaces
  // ---------------------------------------------------------------------------

  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceVariant = Color(0xFF1E293B);
  static const Color darkOnBackground = Color(0xFFF1F5F9);
  static const Color darkOnSurface = Color(0xFFE2E8F0);
  static const Color darkOnSurfaceVariant = Color(0xFF94A3B8);
  static const Color darkOutline = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF1E293B);

  /// Subtle gradient used on auth and dashboard backgrounds (dark).
  static const List<Color> darkGradient = [
    Color(0xFF0F172A),
    Color(0xFF111827),
    Color(0xFF1A1F2E),
  ];

  // ---------------------------------------------------------------------------
  // Role badge colors
  // ---------------------------------------------------------------------------

  static const Color roleSuperAdmin = Color(0xFF111827);
  static const Color roleAdmin = Color(0xFF7C3AED);
  static const Color rolePrincipal = Color(0xFF2563EB);
  static const Color roleTeacher = Color(0xFF0D9488);
  static const Color roleStudent = Color(0xFF06B6D4);
  static const Color roleParent = Color(0xFFEC4899);
  static const Color roleAccountant = Color(0xFFF59E0B);
  static const Color roleLibrarian = Color(0xFF8B5CF6);
  static const Color roleTransport = Color(0xFF10B981);

  // ---------------------------------------------------------------------------
  // Shimmer
  // ---------------------------------------------------------------------------

  static const Color shimmerBaseLight = Color(0xFFE2E8F0);
  static const Color shimmerHighlightLight = Color(0xFFF8FAFC);
  static const Color shimmerBaseDark = Color(0xFF1E293B);
  static const Color shimmerHighlightDark = Color(0xFF334155);
}
