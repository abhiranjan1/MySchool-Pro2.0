import 'package:edu_connect/core/constants/app_constants.dart';

/// Form field validation helpers for EduConnect.
abstract final class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  /// Indian mobile numbers: optional +91, then 10 digits starting 6–9.
  static final RegExp _indianPhoneRegex = RegExp(
    r'^(\+91[\-\s]?)?[6-9]\d{9}$',
  );

  /// Validates that [value] is non-null and non-empty after trimming.
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates a standard email address format.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validates an Indian mobile phone number.
  static String? phoneIndia(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
    if (!_indianPhoneRegex.hasMatch(cleaned)) {
      return 'Enter a valid 10-digit Indian mobile number';
    }
    return null;
  }

  /// Validates password strength.
  ///
  /// Requires at least [AppConstants.minPasswordLength] characters with
  /// uppercase, lowercase, digit, and special character.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;/`~]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  /// Confirms that [confirmPassword] matches [password].
  static String? confirmPassword(String? confirmPassword, String password) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (confirmPassword != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validates a numeric OTP of length [AppConstants.otpLength].
  static String? otp(String? value, {int? length}) {
    final otpLen = length ?? AppConstants.otpLength;
    if (value == null || value.trim().isEmpty) {
      return 'OTP is required';
    }
    final pattern = RegExp('^\\d{$otpLen}\$');
    if (!pattern.hasMatch(value.trim())) {
      return 'Enter a valid $otpLen-digit OTP';
    }
    return null;
  }

  /// Chains multiple validators; returns the first error encountered.
  static String? combine(String? value, List<String? Function(String?)> rules) {
    for (final rule in rules) {
      final error = rule(value);
      if (error != null) return error;
    }
    return null;
  }
}
