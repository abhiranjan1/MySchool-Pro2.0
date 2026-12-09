import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/core/services/notification_service.dart';
import 'package:edu_connect/data/datasources/remote/auth_remote_datasource.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/user_entity.dart';
import 'package:edu_connect/domain/repositories/auth_repository.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Authentication lifecycle states.
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserEntity user;
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  const AuthError(this.message);
  final String message;
}

/// Demo credential catalog for development and QA UI helpers.
abstract final class DemoCredentials {
  static const superAdminEmail = 'superadmin@educonnect.demo';
  static const superAdminPassword = 'superadmin123';

  static const adminEmail = 'admin@educonnect.demo';
  static const adminPassword = 'admin123';

  static const teacherEmail = 'teacher@educonnect.demo';
  static const teacherPassword = 'teacher123';

  static const studentEmail = 'student@educonnect.demo';
  static const studentPassword = 'student123';

  static const parentEmail = 'parent@educonnect.demo';
  static const parentPassword = 'parent123';

  static const accountantEmail = 'accountant@educonnect.demo';
  static const accountantPassword = 'accountant123';

  static const librarianEmail = 'librarian@educonnect.demo';
  static const librarianPassword = 'librarian123';

  static const transportEmail = 'transport@educonnect.demo';
  static const transportPassword = 'transport123';

  static const principalEmail = 'principal@educonnect.demo';
  static const principalPassword = 'principal123';

  static String? emailForRole(UserRole role) => MockData.emailForRole(role);

  static String? passwordForRole(UserRole role) {
    final email = emailForRole(role);
    if (email == null) return null;
    return MockData.demoCredentials[email];
  }

  static UserEntity? userForRole(UserRole role) {
    try {
      return MockData.userForRole(role);
    } on StateError {
      return null;
    }
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthInitial());

  final Ref _ref;

  AuthRepository get _repository => _ref.read(authRepositoryProvider);

  UserEntity? get currentUser {
    final current = state;
    return current is AuthAuthenticated ? current.user : null;
  }

  Future<void> checkSession() async {
    state = const AuthLoading();
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        state = AuthAuthenticated(user);
        _syncPushToken(user);
      } else {
        state = const AuthUnauthenticated();
      }
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> loginEmail(String email, String password) async {
    state = const AuthLoading();
    try {
      final user = await _repository.loginEmail(
        email: email,
        password: password,
      );
      state = AuthAuthenticated(user);
      _syncPushToken(user);
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> loginDemo(UserRole role) async {
    final email = DemoCredentials.emailForRole(role);
    final password = DemoCredentials.passwordForRole(role);
    if (email == null || password == null) {
      state = const AuthError('Demo account not available for this role.');
      return;
    }
    await loginEmail(email, password);
  }

  /// Sends (or re-sends) the OTP to [phone]. Demo mode always "succeeds"
  /// (see [AuthRepositoryImpl.loginOtp]); production mode calls the real
  /// SMS provider through [AuthRemoteDataSource.sendOtp].
  ///
  /// Deliberately returns the outcome instead of routing it through [state]:
  /// this notifier's `state` already doubles as the OTP *verification*
  /// result that `OtpScreen` listens to for navigation, so a resend failure
  /// written there would be indistinguishable from (and could race with) a
  /// verify failure. The caller shows its own snackbar from the return
  /// value / caught exception.
  Future<void> resendOtp(String phone) async {
    await _repository.loginOtp(phone: phone);
  }

  /// Self-service password change for the signed-in user, usable from any
  /// role. Throws [AuthException] on failure (e.g. wrong current password)
  /// so the caller can show it inline without disturbing [state].
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<bool> isBiometricEnabled() => _repository.isBiometricEnabled();

  Future<void> setBiometricEnabled(bool enabled) async {
    await _repository.enableBiometric(enabled: enabled);
  }

  /// Signs in using the cached session from a previous login, gated on the
  /// device's "Biometric login" setting (see [AuthRepository.loginBiometric]).
  /// Surfaces a clear [AuthError] (e.g. "Biometric login is not enabled.")
  /// when the setting is off or there's no cached session, same as
  /// [loginEmail].
  Future<void> loginBiometric() async {
    state = const AuthLoading();
    try {
      final user = await _repository.loginBiometric();
      state = AuthAuthenticated(user);
      _syncPushToken(user);
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    state = const AuthLoading();
    try {
      final user = await _repository.verifyOtp(phone: phone, otp: otp);
      state = AuthAuthenticated(user);
      _syncPushToken(user);
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> forgotPassword(String email) async {
    state = const AuthLoading();
    try {
      await _repository.forgotPassword(email: email);
      state = const AuthUnauthenticated();
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> logout() async {
    final signedOutUser = currentUser;
    try {
      await _repository.logout();
    } on AuthException catch (e) {
      state = AuthError(e.message);
      return;
    }
    state = const AuthUnauthenticated();
    if (signedOutUser != null) {
      // Best-effort, fire-and-forget: never block logout on it.
      NotificationService.instance.clearTokenForUser(signedOutUser.id);
    }
  }

  /// Fire-and-forget: registering a push token is never allowed to affect
  /// the auth flow's own success/failure state.
  void _syncPushToken(UserEntity user) {
    NotificationService.instance.syncTokenForUser(user.id);
  }

  /// Reflects a freshly-uploaded avatar URL into the in-memory auth state
  /// immediately, so the UI updates without waiting for a full profile
  /// refetch. The write to Firestore itself already happened in
  /// [StorageService.pickAndUploadAvatar] — this just keeps this session's
  /// cached [UserEntity] in sync with it.
  void updatePhotoUrl(String url) {
    final current = state;
    if (current is AuthAuthenticated) {
      state = AuthAuthenticated(current.user.copyWith(photoUrl: url));
    }
  }

  void clearError() {
    if (state is AuthError) {
      state = const AuthUnauthenticated();
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  final auth = ref.watch(authProvider);
  return auth is AuthAuthenticated ? auth.user : null;
});
