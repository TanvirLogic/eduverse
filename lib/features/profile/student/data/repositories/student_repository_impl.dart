import 'package:dartz/dartz.dart';
import '../../../../../global/core/data/base_repository.dart';
import '../../../../../global/core/error/failures.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/student_repository.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../datasources/student_remote_data_source.dart';
import '../../../../auth/data/mappers/update_profile_params_mapper.dart';

class StudentRepositoryImpl with BaseRepository implements StudentRepository {
  final StudentRemoteDataSource remoteDataSource;

  StudentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, UserProfileEntity>> getProfile() => safeCall(() async {
    return await remoteDataSource.getProfile();
  });

  @override
  Future<Either<Failure, UserProfileEntity>> updateProfile(
    UpdateProfileParams params,
  ) => safeCall(() async {
    return await remoteDataSource.updateProfile(
      updateProfileParamsToJson(params),
    );
  });
}
