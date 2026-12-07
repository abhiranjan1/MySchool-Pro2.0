import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

/// Convenience extensions for [BuildContext] and [String].
extension BuildContextX on BuildContext {
  /// Current [ThemeData].
  ThemeData get theme => Theme.of(this);

  /// Current [ColorScheme].
  ColorScheme get colorScheme => theme.colorScheme;

  /// Current [TextTheme].
  TextTheme get textTheme => theme.textTheme;

  /// Current [MediaQueryData].
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Screen width in logical pixels.
  double get screenWidth => mediaQuery.size.width;

  /// Screen height in logical pixels.
  double get screenHeight => mediaQuery.size.height;

  /// Whether the device prefers dark mode.
  bool get isDarkMode => theme.brightness == Brightness.dark;

  /// Shows a floating [SnackBar] with optional action.
  void showSnackBar(
    String message, {
    SnackBarAction? action,
    Duration duration = AppConstants.snackBarDuration,
    Color? backgroundColor,
  }) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          duration: duration,
          backgroundColor: backgroundColor,
        ),
      );
  }

  /// Shows a success-styled snackbar.
  void showSuccessSnackBar(String message) {
    showSnackBar(message, backgroundColor: colorScheme.primary);
  }

  /// Shows an error-styled snackbar.
  void showErrorSnackBar(String message) {
    showSnackBar(message, backgroundColor: colorScheme.error);
  }
}

extension StringX on String {
  /// Capitalizes the first character; leaves the rest unchanged.
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes the first character of each word.
  String capitalizeWords() {
    if (isEmpty) return this;
    return split(RegExp(r'\s+')).map((word) => word.capitalize()).join(' ');
  }

  /// Returns null if the string is empty after trimming.
  String? get nullIfEmpty {
    final trimmed = trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Turns a `subject_...` id (e.g. `subject_social_studies`) into a
  /// display label ("Social Studies"). Falls back to the original string,
  /// title-cased, if it doesn't have the `subject_` prefix.
  String get prettifySubject {
    final parts = split('_');
    final label = parts.length > 1 ? parts.sublist(1).join(' ') : this;
    return label.capitalizeWords();
  }
}

extension NullableStringX on String? {
  /// Whether the string is null or blank.
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;

  /// Returns the string or [fallback] if null/empty.
  String orEmpty([String fallback = '']) => isNullOrEmpty ? fallback : this!;
}
