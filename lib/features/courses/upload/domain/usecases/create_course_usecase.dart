import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../repositories/course_upload_repository.dart';

class CreateCourseUseCase
    implements UseCase<Map<String, dynamic>, CreateCourseParams> {
  final CourseUploadRepository repository;

  CreateCourseUseCase(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(
    CreateCourseParams params,
  ) async {
    if (params.title.trim().isEmpty) {
      return Left(ValidationFailure('Title is required'));
    }
    if (params.description.trim().isEmpty) {
      return Left(ValidationFailure('Description is required'));
    }
    if (params.shortDescription.trim().isEmpty) {
      return Left(ValidationFailure('Short description is required'));
    }
    if (params.thumbnailUrl.trim().isEmpty) {
      return Left(ValidationFailure('Thumbnail URL is required'));
    }
    return await repository.createCourse(params);
  }
}
