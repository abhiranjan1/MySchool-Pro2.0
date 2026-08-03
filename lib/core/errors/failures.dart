/// Base class for domain-layer error representations.
///
/// Failures are returned from repositories instead of throwing exceptions
/// so the presentation layer can handle errors uniformly.
sealed class Failure {
  const Failure({required this.message, this.code});

  /// Human-readable error description.
  final String message;

  /// Optional machine-readable error code (e.g. Firebase error code).
  final String? code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => Object.hash(message, code);
}

/// Remote server or API operation failed.
final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'A server error occurred. Please try again.',
    super.code,
  });
}

/// Local cache read/write failed.
final class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Unable to access local data. Please try again.',
    super.code,
  });
}

/// Authentication or authorization failed.
final class AuthFailure extends Failure {
  const AuthFailure({
    super.message = 'Authentication failed. Please sign in again.',
    super.code,
  });
}

/// No network connectivity or request timed out.
final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message =
        'No internet connection. Please check your network and try again.',
    super.code,
  });
}

/// User lacks permission for the requested action.
final class PermissionFailure extends Failure {
  const PermissionFailure({
    super.message = 'You do not have permission to perform this action.',
    super.code,
  });
}

/// Validation failed before reaching the data layer.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
  });
}

/// Catch-all for unexpected failures.
final class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred. Please try again.',
    super.code,
  });
}
