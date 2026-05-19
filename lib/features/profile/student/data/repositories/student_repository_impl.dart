import 'package:dartz/dartz.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/services/logger_service.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/student_repository.dart';
import '../datasources/student_remote_data_source.dart';

class StudentRepositoryImpl implements StudentRepository {
  final StudentRemoteDataSource remoteDataSource;

  StudentRepositoryImpl({required this.remoteDataSource});

  Future<Either<Failure, T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final result = await call();
      return Right(result);
    } on Exception catch (e) {
      AppLogger.e('❌ Repository Error', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> getProfile() =>
      _safeCall(() async {
        return await remoteDataSource.getProfile();
      });
}
