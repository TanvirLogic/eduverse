import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

class ChangePasswordParams {
  final String currentPassword;
  final String newPassword;

  ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });
}

class ChangePasswordUseCase implements UseCase<void, ChangePasswordParams> {
  final AuthRepository repository;

  ChangePasswordUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ChangePasswordParams params) async {
    if (params.currentPassword.isEmpty) {
      return Left(ValidationFailure('Current password is required'));
    }
    if (params.newPassword.isEmpty) {
      return Left(ValidationFailure('New password is required'));
    }
    if (params.newPassword.length < 8) {
      return Left(ValidationFailure('Password must be at least 8 characters'));
    }
    return await repository.changePassword(params.currentPassword, params.newPassword);
  }
}
