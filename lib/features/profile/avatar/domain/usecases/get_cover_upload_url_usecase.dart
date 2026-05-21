import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../repositories/avatar_repository.dart';

/// Parameters for [GetCoverUploadUrlUseCase].
class GetCoverUploadUrlParams {
  final String filename;
  final String contentType;

  const GetCoverUploadUrlParams({
    required this.filename,
    required this.contentType,
  });
}

/// Use case for requesting a presigned S3 upload URL for a cover photo.
class GetCoverUploadUrlUseCase
    implements UseCase<Map<String, dynamic>, GetCoverUploadUrlParams> {
  final AvatarRepository repository;

  GetCoverUploadUrlUseCase(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(
    GetCoverUploadUrlParams params,
  ) async {
    if (params.filename.isEmpty) {
      return Left(ValidationFailure('Filename is required'));
    }
    if (params.contentType.isEmpty) {
      return Left(ValidationFailure('Content type is required'));
    }

    return await repository.getCoverUploadUrl(
      filename: params.filename,
      contentType: params.contentType,
    );
  }
}
