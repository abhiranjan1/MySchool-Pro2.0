/// Data-layer exceptions thrown by remote or local data sources.
///
/// These are caught in repositories and mapped to [Failure] subclasses.
sealed class AppException implements Exception {
  const AppException({required this.message, this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AppException(message: $message, code: $code)';
}

/// Thrown when a remote server or API call fails.
class ServerException extends AppException {
  const ServerException({
    super.message = 'Server error',
    super.code,
  });
}

/// Thrown when local cache operations fail.
class CacheException extends AppException {
  const CacheException({
    super.message = 'Cache error',
    super.code,
  });
}

/// Thrown during sign-in, sign-out, or token refresh.
class AuthException extends AppException {
  const AuthException({
    super.message = 'Authentication error',
    super.code,
  });
}

/// Thrown when the device is offline or a request times out.
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'Network error',
    super.code,
  });
}

/// Thrown when the user lacks required permissions.
class PermissionException extends AppException {
  const PermissionException({
    super.message = 'Permission denied',
    super.code,
  });
}

/// Thrown when input validation fails at the data layer.
class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.code,
  });
}

/// Thrown for unclassified errors.
class UnknownException extends AppException {
  const UnknownException({
    super.message = 'Unknown error',
    super.code,
  });
}
