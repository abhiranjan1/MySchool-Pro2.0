import 'dart:async';

import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/data/datasources/local/auth_local_datasource.dart';
import 'package:edu_connect/data/datasources/remote/auth_remote_datasource.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/repositories/school_repository_impl.dart';
import 'package:edu_connect/domain/entities/user_entity.dart';
import 'package:edu_connect/domain/repositories/auth_repository.dart';
import 'package:edu_connect/domain/repositories/school_repository.dart';

/// Auth repository with demo-mode support and Firebase fallback.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    bool? useDemoMode,
  }) : _remote = remoteDataSource,
       _local = localDataSource,
       _useDemoMode = useDemoMode ?? AppConstants.useDemoMode,
       // Must forward the SAME resolved useDemoMode here, not just read the
       // global AppConstants.useDemoMode again — otherwise a caller that
       // explicitly passes useDemoMode: true (e.g. a test overriding
       // authRepositoryProvider to force the demo path while
       // AppConstants.useDemoMode is correctly false for the real, live
       // deployment) still has every _assertSchoolAccessible() call hit
       // real Firestore through this nested repository and throw
       // "[core/no-app]", since SchoolRepositoryImpl() with no argument
       // falls back to the global constant on its own. That mismatch is
       // exactly what silently broke the demo-login regression tests the
       // moment go-live flipped the global flag to false.
       _schoolRepository = SchoolRepositoryImpl(
         useDemoMode: useDemoMode ?? AppConstants.useDemoMode,
       ) {
    if (_useDemoMode) {
      _demoAuthController = StreamController<UserEntity?>.broadcast();
    }
  }

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final bool _useDemoMode;
  final SchoolRepository _schoolRepository;

  UserEntity? _demoCurrentUser;
  StreamController<UserEntity?>? _demoAuthController;

  /// Blocks sign-in/session-restore for a school the Super Admin has
  /// deactivated or whose subscription has lapsed. The Super Admin itself
  /// belongs to no single school, so it is never gated here.
  Future<void> _assertSchoolAccessible(UserEntity user) async {
    if (user.role == UserRole.superAdmin) return;
    final schoolId = user.schoolId;
    if (schoolId == null) return;

    final school = await _schoolRepository.getSchoolById(schoolId);
    if (school == null || school.isAccessible) return;

    throw AuthException(
      school.isActive
          ? "Your school's subscription has expired. Please contact support to renew."
          : "Your school's access has been suspended. Please contact your administrator.",
      code: 'school-inactive',
    );
  }

  @override
  Future<UserEntity> loginEmail({
    required String email,
    required String password,
  }) async {
    if (_useDemoMode) {
      return _demoLoginEmail(email: email, password: password);
    }

    final user = await _remote.signInWithEmail(
      email: email,
      password: password,
    );
    await _assertSchoolAccessible(user);
    await _local.cacheUser(user);
    await _local.saveTokens(authToken: user.id);
    return user;
  }

  Future<UserEntity> _demoLoginEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!MockData.validateCredentials(normalizedEmail, password)) {
      throw const AuthException(
        'Invalid email or password.',
        code: 'invalid-credentials',
      );
    }

    final user = MockData.userForEmail(normalizedEmail);
    await _assertSchoolAccessible(user);
    _demoCurrentUser = user;
    await _local.cacheUser(user);
    await _local.saveTokens(authToken: 'demo_token_${user.id}');
    _demoAuthController?.add(user);
    return user;
  }

  @override
  Future<void> loginOtp({required String phone}) async {
    if (_useDemoMode) {
      // Demo mode simulates OTP sent successfully.
      return;
    }
    await _remote.sendOtp(phone: phone);
  }

  @override
  Future<UserEntity> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    if (_useDemoMode) {
      if (otp == '123456') {
        final user = MockData.userForEmail('student@educonnect.demo');
        await _assertSchoolAccessible(user);
        _demoCurrentUser = user;
        await _local.cacheUser(user);
        _demoAuthController?.add(user);
        return user;
      }
      throw const AuthException('Invalid OTP.', code: 'invalid-otp');
    }

    final user = await _remote.verifyOtp(phone: phone, otp: otp);
    await _assertSchoolAccessible(user);
    await _local.cacheUser(user);
    return user;
  }

  @override
  Future<void> logout() async {
    if (_useDemoMode) {
      _demoCurrentUser = null;
      await _local.clearSession();
      _demoAuthController?.add(null);
      return;
    }

    await _remote.signOut();
    await _local.clearSession();
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    if (_useDemoMode) {
      // Simulate success in demo mode.
      return;
    }
    await _remote.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_useDemoMode) {
      // Simulate success in demo mode — there's no real Firebase Auth user
      // to change a password on.
      return;
    }
    await _remote.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _useDemoMode
        ? (_demoCurrentUser ?? await _local.getCachedUser())
        : await _remote.getCurrentUser();
    // Re-checked on every session restore (not just at login) so a school
    // deactivated — or whose plan lapses — mid-session is caught the next
    // time the app opens, not just on the next fresh sign-in.
    if (user != null) await _assertSchoolAccessible(user);
    return user;
  }

  @override
  Stream<UserEntity?> streamAuthState() {
    if (_useDemoMode) {
      final controller = _demoAuthController;
      if (controller == null) {
        return Stream.value(_demoCurrentUser);
      }
      return controller.stream;
    }
    return _remote.authStateChanges();
  }

  @override
  Future<void> enableBiometric({required bool enabled}) async {
    await _local.saveBiometricEnabled(enabled: enabled);
  }

  @override
  Future<bool> isBiometricEnabled() => _local.isBiometricEnabled();

  @override
  Future<UserEntity> loginBiometric() async {
    final isEnabled = await _local.isBiometricEnabled();
    if (!isEnabled) {
      throw const AuthException(
        'Biometric login is not enabled.',
        code: 'biometric-disabled',
      );
    }

    final cached = await _local.getCachedUser();
    if (cached == null) {
      throw const AuthException(
        'No cached session for biometric login.',
        code: 'no-cached-session',
      );
    }
    await _assertSchoolAccessible(cached);

    if (_useDemoMode) {
      _demoCurrentUser = cached;
      _demoAuthController?.add(cached);
    }

    return cached;
  }

  void dispose() {
    _demoAuthController?.close();
  }
}
