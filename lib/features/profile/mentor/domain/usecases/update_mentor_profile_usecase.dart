import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../../../student/domain/entities/user_profile_entity.dart';
import '../../../student/domain/usecases/update_profile_usecase.dart';
import '../repositories/mentor_repository.dart';

class UpdateMentorProfileUseCase
    implements UseCase<UserProfileEntity, UpdateProfileParams> {
  final MentorRepository repository;

  UpdateMentorProfileUseCase(this.repository);

  @override
  Future<Either<Failure, UserProfileEntity>> call(
    UpdateProfileParams params,
  ) async {
    return await repository.updateProfile(params);
  }
}
