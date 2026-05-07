import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../entities/user_entity.dart';

/// Contract for Authentication Repository
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> register(Map<String, dynamic> userData);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, UserEntity>> getCurrentUser();
}
