/// Base class for all failures in the application
abstract class Failure {
  final String message;
  const Failure(this.message);
}

/// Generic failure for server-related errors
class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server Error']) : super(message);
}

/// Generic failure for cache-related errors
class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache Error']) : super(message);
}
