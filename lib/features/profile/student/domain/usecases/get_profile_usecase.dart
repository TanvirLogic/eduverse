import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/student_repository.dart';

class GetProfileUseCase implements UseCase<UserProfileEntity, NoParams> {
  final StudentRepository repository;
  GetProfileUseCase(this.repository);

  @override
  Future<Either<Failure, UserProfileEntity>> call(NoParams params) async {
    return await repository.getProfile();
  }
}
