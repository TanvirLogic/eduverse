import 'package:dartz/dartz.dart';

import '../../../../../global/core/data/base_repository.dart';
import '../../../../../global/core/error/failures.dart';
import '../../../student/domain/entities/user_profile_entity.dart';
import '../../../student/domain/usecases/update_profile_usecase.dart';
import '../../domain/repositories/mentor_repository.dart';
import '../../../../auth/data/mappers/update_profile_params_mapper.dart';
import '../datasources/mentor_remote_data_source.dart';

class MentorRepositoryImpl with BaseRepository implements MentorRepository {
  final MentorRemoteDataSource remoteDataSource;

  MentorRepositoryImpl({required this.remoteDataSource});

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
