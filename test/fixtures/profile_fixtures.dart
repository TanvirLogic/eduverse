import 'package:dartz/dartz.dart';
import 'package:edtech/features/profile/student/domain/entities/user_profile_entity.dart';
import 'package:edtech/features/profile/student/domain/repositories/student_repository.dart';
import 'package:edtech/features/profile/student/domain/usecases/get_profile_usecase.dart';
import 'package:edtech/global/core/error/failures.dart';
import 'package:edtech/global/core/usecase/usecase.dart';

/// Default test profile fixture.
const testProfile = UserProfileEntity(
  id: '1',
  name: 'Arif Hossain',
  username: '@arif_hossain',
  role: 'Student',
  bio:
      'A passionate UI/UX Designer passionate about creating intuitive digital experiences.',
  imageUrl: 'https://example.com/avatar.jpg',
  videoCount: 12,
  courseCount: 8,
);

/// A mock use case for testing that always succeeds.
class MockGetProfileUseCase implements GetProfileUseCase {
  @override
  final StudentRepository repository;

  MockGetProfileUseCase(this.repository);

  @override
  Future<Either<Failure, UserProfileEntity>> call(NoParams params) async {
    return Right(testProfile);
  }
}

/// A mock repository for testing.
class MockStudentRepository implements StudentRepository {
  @override
  Future<Either<Failure, UserProfileEntity>> getProfile() async {
    return Right(testProfile);
  }
}
