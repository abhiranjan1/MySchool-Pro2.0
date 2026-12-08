import 'package:edu_connect/domain/entities/user_entity.dart';

/// Contract for authentication and session management.
abstract class AuthRepository {
  /// Signs in with email and password.
  Future<UserEntity> loginEmail({
    required String email,
    required String password,
  });

  /// Initiates OTP login by sending a code to [phone].
  Future<void> loginOtp({required String phone});

  /// Verifies the OTP sent to [phone] and returns the authenticated user.
  Future<UserEntity> verifyOtp({required String phone, required String otp});

  /// Signs out the current user and clears local session data.
  Future<void> logout();

  /// Sends a password reset email to [email].
  Future<void> forgotPassword({required String email});

  /// Changes the signed-in user's own password (requires re-entering the
  /// current one).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Returns the currently authenticated user, or null if not signed in.
  Future<UserEntity?> getCurrentUser();

  /// Emits auth state changes (user or null when signed out).
  Stream<UserEntity?> streamAuthState();

  /// Persists whether biometric login is enabled for this device.
  Future<void> enableBiometric({required bool enabled});

  /// Whether biometric login was previously enabled on this device.
  Future<bool> isBiometricEnabled();

  /// Signs in using device biometrics when previously enabled.
  Future<UserEntity> loginBiometric();
}
