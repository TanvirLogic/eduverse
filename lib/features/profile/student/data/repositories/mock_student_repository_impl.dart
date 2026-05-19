import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/student_repository.dart';

/// Returns hardcoded mock profile data so the UI is visible without a real API.
///
/// Swap to [StudentRepositoryImpl] in [ProviderSetup] when the backend is ready.
class MockStudentRepositoryImpl implements StudentRepository {
  @override
  Future<Either<Failure, UserProfileEntity>> getProfile() async {
    // Simulate a short network delay so the loading spinner is visible.
    await Future.delayed(const Duration(milliseconds: 800));

    return Right(
      UserProfileEntity(
        id: '1',
        name: 'Arif Hossain',
        username: '@arif_hossain',
        role: 'Student',
        bio:
            'Passionate about UI/UX design. Love to learn new skills and improve myself every day.',
        imageUrl: '', // empty → CircleAvatar shows initials/fallback
        videoCount: 128,
        courseCount: 36,
      ),
    );
  }
}
