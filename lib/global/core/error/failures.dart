import 'package:equatable/equatable.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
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
