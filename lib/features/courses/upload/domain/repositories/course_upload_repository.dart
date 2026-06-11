import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';

class GetUploadUrlsParams {
  final String thumbnailFilename;
  final String thumbnailContentType;
  final String? videoFilename;
  final String? videoContentType;

  const GetUploadUrlsParams({
    required this.thumbnailFilename,
    required this.thumbnailContentType,
    this.videoFilename,
    this.videoContentType,
  });
}

class CreateCourseParams {
  final String title;
  final String description;
  final String shortDescription;
  final String requirements;
  final String thumbnailUrl;
  final String? introVideoUrl;
  final String language;
  final String level;
  final String type;
  final double price;

  const CreateCourseParams({
    required this.title,
    required this.description,
    required this.shortDescription,
    this.requirements = '',
    required this.thumbnailUrl,
    this.introVideoUrl,
    this.language = 'English',
    required this.level,
    required this.type,
    required this.price,
  });
}

abstract class CourseUploadRepository {
  Future<Either<Failure, Map<String, dynamic>>> getUploadUrls(
    GetUploadUrlsParams params,
  );

  Future<Either<Failure, Map<String, dynamic>>> createCourse(
    CreateCourseParams params,
  );
}
