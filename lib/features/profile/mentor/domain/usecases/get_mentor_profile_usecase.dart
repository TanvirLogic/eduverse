import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../../../student/domain/entities/user_profile_entity.dart';
import '../repositories/mentor_repository.dart';

class GetMentorProfileUseCase implements UseCase<UserProfileEntity, NoParams> {
  final MentorRepository repository;

  GetMentorProfileUseCase(this.repository);

  @override
  Future<Either<Failure, UserProfileEntity>> call(NoParams params) async {
    return await repository.getProfile();
  }
}
