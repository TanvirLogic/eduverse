import 'package:flutter/foundation.dart';
import '../../../domain/entities/course_entity.dart';
import '../../../domain/entities/lesson_entity.dart';
import '../../../domain/entities/module_entity.dart';
import '../../../domain/entities/review_entity.dart';
import '../../domain/usecases/get_enrolled_course_usecase.dart';
import '../../../../../global/core/error/failures.dart';

class EnrolledCourseProvider extends ChangeNotifier {
  final GetEnrolledCourseUseCase _getEnrolledCourseUseCase;

  EnrolledCourseProvider({required GetEnrolledCourseUseCase getEnrolledCourseUseCase})
      : _getEnrolledCourseUseCase = getEnrolledCourseUseCase;

  CourseEntity? _course;
  bool _isLoading = false;
  String? _errorMessage;

  CourseEntity? get course => _course;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCourse(String courseId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _getEnrolledCourseUseCase(courseId);
    result.fold(
      (Failure failure) {
        _errorMessage = failure.message;
        _course = _mockEnrolledCourse();
      },
      (CourseEntity course) {
        _course = course;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  CourseEntity _mockEnrolledCourse() {
    return CourseEntity(
      id: '1',
      title: 'Full-Stack AI Development 2027',
      description:
          'This course will help you learn from basic to advanced concepts with practical examples and real world projects to development.',
      instructorName: 'Sarah Wilson',
      instructorTitle: 'Senior Full-Stack Developer',
      level: 'Advanced',
      language: 'French',
      price: 67.67,
      rating: 4.9,
      videosCount: 25,
      resourcesCount: 8,
      modules: [
        ModuleEntity(
          title: 'Getting Started with Web Development',
          lessonsCount: '4 lessons',
          lessons: [
            LessonEntity(title: 'Setting Up Your Environment', duration: '18:20', isLocked: false),
            LessonEntity(title: 'Course Introduction', duration: '5:30', isLocked: false),
            LessonEntity(title: 'HTML Fundamentals', duration: '18:20', isLocked: false),
            LessonEntity(title: 'CSS Basics', duration: '18:20', isLocked: false),
          ],
        ),
        ModuleEntity(
          title: 'Advanced JavaScript Concepts',
          lessonsCount: '3 lessons',
          lessons: [
            LessonEntity(title: 'Variables & Scope Deep Dive', duration: '12:40', isLocked: false),
          ],
        ),
      ],
      reviews: [
        ReviewEntity(
          name: 'Nazmul Hassan',
          timeAgo: '2Days Ago',
          rating: 5,
          comment:
              'Excellent course! The instructor explains everything clearly and the projects are very practical. Highly recommended for anyone wanting to become a full-stack developer.',
          imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=150',
        ),
        ReviewEntity(
          name: 'Nazmul Hassan',
          timeAgo: '1 week ago',
          rating: 5,
          comment: 'Best investment I\'ve made in my career. Got a job as a junior developer within 3 months of completing this course!',
          imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=150',
        ),
        ReviewEntity(
          name: 'Nazmul Hassan',
          timeAgo: '2Days Ago',
          rating: 5,
          comment: 'This course is truly incredible. Every single module layout concept is perfectly detailed.',
          imageUrl: 'https://images.unsplash.com/photo-1628157582853-a796fa650a6a?q=80&w=150',
        ),
      ],
    );
  }
}
