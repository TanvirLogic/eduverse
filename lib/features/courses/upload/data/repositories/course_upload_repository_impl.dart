import 'package:dartz/dartz.dart';

import '../../../../../global/core/data/base_repository.dart';
import '../../../../../global/core/error/failures.dart';
import '../../domain/repositories/course_upload_repository.dart';
import '../datasources/course_upload_data_source.dart';

class CourseUploadRepositoryImpl
    with BaseRepository
    implements CourseUploadRepository {
  final CourseUploadRemoteDataSource remoteDataSource;

  CourseUploadRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Map<String, dynamic>>> getUploadUrls(
    GetUploadUrlsParams params,
  ) =>
      safeCall(() => remoteDataSource.getUploadUrls(
            thumbnailFilename: params.thumbnailFilename,
            thumbnailContentType: params.thumbnailContentType,
            videoFilename: params.videoFilename,
            videoContentType: params.videoContentType,
          ));

  @override
  Future<Either<Failure, Map<String, dynamic>>> createCourse(
    CreateCourseParams params,
  ) =>
      safeCall(() => remoteDataSource.createCourse({
            'title': params.title,
            'description': params.description,
            'shortDescription': params.shortDescription,
            'requirements': params.requirements,
            'thumbnailUrl': params.thumbnailUrl,
            if (params.introVideoUrl != null)
              'introVideoUrl': params.introVideoUrl,
            'language': params.language,
            'level': params.level,
            'type': params.type,
            'price': params.price,
          }));
}
