import 'package:dartz/dartz.dart';

import '../error/failures.dart';

/// Mixin that provides a common [safeCall] helper for repository
/// implementations.
///
/// Wraps any data-source call in a try/catch so callers always receive a
/// typed [Either<Failure, T>] instead of raw exceptions.
mixin BaseRepository {
  /// Executes [call], returning `Right(result)` on success or `Left(Failure)`
  /// on any exception.
  Future<Either<Failure, T>> safeCall<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
