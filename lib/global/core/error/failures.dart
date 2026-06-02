/// Base class for all failures in the application
abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure && runtimeType == other.runtimeType && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

/// Generic failure for server-related errors
class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server Error']) : super(message);
}

/// Generic failure for cache-related errors
class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache Error']) : super(message);
}

/// Failure for input validation errors
class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Validation Error'])
    : super(message);
}

/// Failure indicating the session has expired and the user needs to
/// log in again.  Thrown by [AuthHttpClient] when token refresh fails.
class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure([String message = 'Session expired'])
    : super(message);
}
