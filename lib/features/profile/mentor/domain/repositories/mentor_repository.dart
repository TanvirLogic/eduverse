import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../student/domain/entities/user_profile_entity.dart';

abstract class MentorRepository {
  Future<Either<Failure, UserProfileEntity>> getProfile();
}
