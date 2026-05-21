import 'package:dartz/dartz.dart';

import '../../../../../global/core/error/failures.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../repositories/avatar_repository.dart';

/// Parameters for [ConfirmCoverUploadUseCase].
class ConfirmCoverUploadParams {
  final String fileUrl;

  const ConfirmCoverUploadParams({required this.fileUrl});
}

/// Use case for confirming a cover photo upload after the image has been
/// uploaded to the presigned S3 URL.
class ConfirmCoverUploadUseCase
    implements UseCase<void, ConfirmCoverUploadParams> {
  final AvatarRepository repository;

  ConfirmCoverUploadUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ConfirmCoverUploadParams params) async {
    if (params.fileUrl.isEmpty) {
      return Left(ValidationFailure('File URL is required'));
    }

    final uri = Uri.tryParse(params.fileUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return Left(ValidationFailure('Invalid file URL format'));
    }

    return await repository.confirmCoverUpload(fileUrl: params.fileUrl);
  }
}
