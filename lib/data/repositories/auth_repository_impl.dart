import 'dart:async';

import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/data/datasources/local/auth_local_datasource.dart';
import 'package:edu_connect/data/datasources/remote/auth_remote_datasource.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/user_entity.dart';
import 'package:edu_connect/domain/repositories/auth_repository.dart';

/// Auth repository with demo-mode support and Firebase fallback.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    bool? useDemoMode,
  }) : _remote = remoteDataSource,
       _local = localDataSource,
       _useDemoMode = useDemoMode ?? AppConstants.useDemoMode {
    if (_useDemoMode) {
      _demoAuthController = StreamController<UserEntity?>.broadcast();
    }
  }

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final bool _useDemoMode;

  UserEntity? _demoCurrentUser;
  StreamController<UserEntity?>? _demoAuthController;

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
        _demoCurrentUser = user;
        await _local.cacheUser(user);
        _demoAuthController?.add(user);
        return user;
      }
      throw const AuthException('Invalid OTP.', code: 'invalid-otp');
    }

    final user = await _remote.verifyOtp(phone: phone, otp: otp);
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
  Future<UserEntity?> getCurrentUser() async {
    if (_useDemoMode) {
      return _demoCurrentUser ?? await _local.getCachedUser();
    }
    return _remote.getCurrentUser();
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
