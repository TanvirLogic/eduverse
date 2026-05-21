import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../repositories/avatar_repository.dart';

/// Parameters for [GetAvatarUploadUrlUseCase].
class GetAvatarUploadUrlParams {
  final String filename;
  final String contentType;

  const GetAvatarUploadUrlParams({
    required this.filename,
    required this.contentType,
  });
}

/// Use case for requesting a presigned S3 upload URL.
///
/// Validates inputs before delegating to the repository.
class GetAvatarUploadUrlUseCase
    implements UseCase<Map<String, dynamic>, GetAvatarUploadUrlParams> {
  final AvatarRepository repository;

  GetAvatarUploadUrlUseCase(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(
    GetAvatarUploadUrlParams params,
  ) async {
    // Input validation
    if (params.filename.isEmpty) {
      return Left(ValidationFailure('Filename is required'));
    }
    if (params.contentType.isEmpty) {
      return Left(ValidationFailure('Content type is required'));
    }

    return await repository.getUploadUrl(
      filename: params.filename,
      contentType: params.contentType,
    );
  }
}
