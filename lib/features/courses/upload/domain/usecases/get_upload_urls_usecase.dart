import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../repositories/course_upload_repository.dart';

class GetUploadUrlsUseCase
    implements UseCase<Map<String, dynamic>, GetUploadUrlsParams> {
  final CourseUploadRepository repository;

  GetUploadUrlsUseCase(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(
    GetUploadUrlsParams params,
  ) async {
    if (params.thumbnailFilename.isEmpty) {
      return Left(ValidationFailure('Thumbnail filename is required'));
    }
    if (params.thumbnailContentType.isEmpty) {
      return Left(ValidationFailure('Thumbnail content type is required'));
    }
    return await repository.getUploadUrls(params);
  }
}
