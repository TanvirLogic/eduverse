import 'package:dartz/dartz.dart';
import '../../../../../global/core/data/base_repository.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../domain/entities/course_entity.dart';
import '../../domain/repositories/courses_repository.dart';
import '../datasources/courses_remote_data_source.dart';
import '../models/course_model.dart';

class CoursesRepositoryImpl with BaseRepository implements CoursesRepository {
  final CoursesRemoteDataSource remoteDataSource;
  CoursesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CourseEntity>> getCourseDetails(String courseId) =>
      safeCall(() async {
        final data = await remoteDataSource.getCourseDetails(courseId);
        return CourseModel.fromJson(data);
      });

  @override
  Future<Either<Failure, CourseEntity>> getEnrolledCourse(String courseId) =>
      safeCall(() async {
        final data = await remoteDataSource.getEnrolledCourse(courseId);
        return CourseModel.fromJson(data);
      });
}
