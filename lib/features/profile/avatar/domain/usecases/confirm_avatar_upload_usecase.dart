import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../repositories/avatar_repository.dart';

/// Parameters for [ConfirmAvatarUploadUseCase].
class ConfirmAvatarUploadParams {
  final String fileUrl;

  const ConfirmAvatarUploadParams({required this.fileUrl});
}

/// Use case for confirming an avatar upload after the image has been
/// uploaded to the presigned S3 URL.
class ConfirmAvatarUploadUseCase
    implements UseCase<void, ConfirmAvatarUploadParams> {
  final AvatarRepository repository;

  ConfirmAvatarUploadUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ConfirmAvatarUploadParams params) async {
    if (params.fileUrl.isEmpty) {
      return Left(ValidationFailure('File URL is required'));
    }

    final uri = Uri.tryParse(params.fileUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return Left(ValidationFailure('Invalid file URL format'));
    }

    return await repository.confirmUpload(fileUrl: params.fileUrl);
  }
}
