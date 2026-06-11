import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../../../domain/entities/course_entity.dart';
import '../repositories/courses_repository.dart';

class GetEnrolledCourseUseCase implements UseCase<CourseEntity, String> {
  final CoursesRepository repository;
  GetEnrolledCourseUseCase(this.repository);

  @override
  Future<Either<Failure, CourseEntity>> call(String courseId) =>
      repository.getEnrolledCourse(courseId);
}
