import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../student/domain/entities/user_profile_entity.dart';
import '../../../student/domain/usecases/update_profile_usecase.dart';

abstract class MentorRepository {
  Future<Either<Failure, UserProfileEntity>> getProfile();

  Future<Either<Failure, UserProfileEntity>> updateProfile(
    UpdateProfileParams params,
  );
}
