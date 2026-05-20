import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/student_repository.dart';

/// Parameters for updating the student profile.
///
/// All fields are optional — only non-null values are sent to the API.
class UpdateProfileParams {
  final String? name;
  final String? username;
  final String? profession;
  final String? dob;
  final String? bio;
  final String? country;
  final String? phone;
  final String? gender;
  final List<SocialLinkParam>? socialLinks;

  const UpdateProfileParams({
    this.name,
    this.username,
    this.profession,
    this.dob,
    this.bio,
    this.country,
    this.phone,
    this.gender,
    this.socialLinks,
  });
}

/// A single social link entry within [UpdateProfileParams].
class SocialLinkParam {
  final String platform;
  final String url;

  const SocialLinkParam({required this.platform, required this.url});
}

class UpdateProfileUseCase
    implements UseCase<UserProfileEntity, UpdateProfileParams> {
  final StudentRepository repository;

  UpdateProfileUseCase(this.repository);

  @override
  Future<Either<Failure, UserProfileEntity>> call(
    UpdateProfileParams params,
  ) async {
    // Delegate serialization to the data layer via the repository
    return await repository.updateProfile(params);
  }
}
