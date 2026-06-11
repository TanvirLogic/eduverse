import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../domain/entities/course_entity.dart';

abstract class CoursesRepository {
  Future<Either<Failure, CourseEntity>> getCourseDetails(String courseId);
  Future<Either<Failure, CourseEntity>> getEnrolledCourse(String courseId);
}
