import 'package:dartz/dartz.dart';

import '../../../../../global/core/data/base_repository.dart';
import '../../../../../global/core/error/failures.dart';
import '../../domain/repositories/avatar_repository.dart';
import '../datasources/avatar_remote_data_source.dart';

class AvatarRepositoryImpl with BaseRepository implements AvatarRepository {
  final AvatarRemoteDataSource remoteDataSource;

  AvatarRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Map<String, dynamic>>> getUploadUrl({
    required String filename,
    required String contentType,
  }) => safeCall(() async {
    final model = await remoteDataSource.getUploadUrl(
      filename: filename,
      contentType: contentType,
    );
    return model.toJson();
  });

  @override
  Future<Either<Failure, void>> confirmUpload({required String fileUrl}) =>
      safeCall(() => remoteDataSource.confirmUpload(fileUrl: fileUrl));

  @override
  Future<Either<Failure, Map<String, dynamic>>> getCoverUploadUrl({
    required String filename,
    required String contentType,
  }) => safeCall(() async {
    final model = await remoteDataSource.getCoverUploadUrl(
      filename: filename,
      contentType: contentType,
    );
    return model.toJson();
  });

  @override
  Future<Either<Failure, void>> confirmCoverUpload({required String fileUrl}) =>
      safeCall(() => remoteDataSource.confirmCoverUpload(fileUrl: fileUrl));
}
