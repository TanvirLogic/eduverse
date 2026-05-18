import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../entities/user_profile_entity.dart';

abstract class StudentRepository {
  Future<Either<Failure, UserProfileEntity>> getProfile();
}
