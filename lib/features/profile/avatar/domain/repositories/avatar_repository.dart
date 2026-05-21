import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';

/// Repository interface for avatar upload operations.
///
/// Shared by both student and mentor profile pages.
abstract class AvatarRepository {
  /// Requests a presigned S3 upload URL for an avatar image.
  ///
  /// Returns a map with `uploadUrl` and `fileUrl` keys.
  Future<Either<Failure, Map<String, dynamic>>> getUploadUrl({
    required String filename,
    required String contentType,
  });

  /// Confirms that the avatar was uploaded to the given [fileUrl].
  Future<Either<Failure, void>> confirmUpload({required String fileUrl});

  /// Requests a presigned S3 upload URL for a cover photo.
  Future<Either<Failure, Map<String, dynamic>>> getCoverUploadUrl({
    required String filename,
    required String contentType,
  });

  /// Confirms that the cover photo was uploaded to the given [fileUrl].
  Future<Either<Failure, void>> confirmCoverUpload({required String fileUrl});
}
