import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Interface for all use cases in the application
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams {}
