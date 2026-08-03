import 'package:edu_connect/data/models/user_model.dart';
import 'package:hive/hive.dart';

/// Local persistence keys for auth-related Hive storage.
abstract final class AuthLocalKeys {
  static const String rememberMe = 'remember_me';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String biometricEnabled = 'biometric_enabled';
  static const String cachedUser = 'cached_user';
}

/// Contract for local auth session persistence via Hive.
abstract class AuthLocalDataSource {
  Future<void> saveRememberMe({required bool enabled});

  Future<bool> isRememberMeEnabled();

  Future<void> saveTokens({
    required String authToken,
    String? refreshToken,
  });

  Future<String?> getAuthToken();

  Future<String?> getRefreshToken();

  Future<void> clearTokens();

  Future<void> saveBiometricEnabled({required bool enabled});

  Future<bool> isBiometricEnabled();

  Future<void> cacheUser(UserModel user);

  Future<UserModel?> getCachedUser();

  Future<void> clearSession();
}

/// Hive-backed implementation of [AuthLocalDataSource].
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({required Box<dynamic> userBox})
      : _userBox = userBox;

  final Box<dynamic> _userBox;

  @override
  Future<void> saveRememberMe({required bool enabled}) async {
    await _userBox.put(AuthLocalKeys.rememberMe, enabled);
  }

  @override
  Future<bool> isRememberMeEnabled() async {
    return _userBox.get(AuthLocalKeys.rememberMe, defaultValue: false)
        as bool;
  }

  @override
  Future<void> saveTokens({
    required String authToken,
    String? refreshToken,
  }) async {
    await _userBox.put(AuthLocalKeys.authToken, authToken);
    if (refreshToken != null) {
      await _userBox.put(AuthLocalKeys.refreshToken, refreshToken);
    }
  }

  @override
  Future<String?> getAuthToken() async {
    return _userBox.get(AuthLocalKeys.authToken) as String?;
  }

  @override
  Future<String?> getRefreshToken() async {
    return _userBox.get(AuthLocalKeys.refreshToken) as String?;
  }

  @override
  Future<void> clearTokens() async {
    await _userBox.delete(AuthLocalKeys.authToken);
    await _userBox.delete(AuthLocalKeys.refreshToken);
  }

  @override
  Future<void> saveBiometricEnabled({required bool enabled}) async {
    await _userBox.put(AuthLocalKeys.biometricEnabled, enabled);
  }

  @override
  Future<bool> isBiometricEnabled() async {
    return _userBox.get(AuthLocalKeys.biometricEnabled, defaultValue: false)
        as bool;
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    await _userBox.put(AuthLocalKeys.cachedUser, user.toJson());
    await _userBox.put(AuthLocalKeys.userId, user.id);
    await _userBox.put(AuthLocalKeys.userEmail, user.email);
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final raw = _userBox.get(AuthLocalKeys.cachedUser);
    if (raw is Map) {
      return UserModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  @override
  Future<void> clearSession() async {
    await _userBox.delete(AuthLocalKeys.cachedUser);
    await _userBox.delete(AuthLocalKeys.userId);
    await _userBox.delete(AuthLocalKeys.userEmail);
    await clearTokens();
  }
}
