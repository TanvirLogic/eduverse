import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../entities/user_profile_entity.dart';
import '../usecases/update_profile_usecase.dart';

abstract class StudentRepository {
  Future<Either<Failure, UserProfileEntity>> getProfile();

  Future<Either<Failure, UserProfileEntity>> updateProfile(
    UpdateProfileParams params,
  );
}
