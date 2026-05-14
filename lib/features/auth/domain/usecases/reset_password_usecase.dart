import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class ResetPasswordParams {
  final String email;
  final String code;
  final String newPassword;
  ResetPasswordParams({
    required this.email,
    required this.code,
    required this.newPassword,
  });
}

class ResetPasswordUseCase implements UseCase<void, ResetPasswordParams> {
  final AuthRepository repository;

  ResetPasswordUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ResetPasswordParams params) async {
    if (params.email.isEmpty)
      return Left(ValidationFailure('Email is required'));
    if (params.code.isEmpty)
      return Left(ValidationFailure('OTP code is required'));
    if (params.newPassword.isEmpty)
      return Left(ValidationFailure('New password is required'));
    if (params.newPassword.length < 6) {
      return Left(ValidationFailure('Password must be at least 6 characters'));
    }
    return await repository.resetPassword(
      params.email,
      params.code,
      params.newPassword,
    );
  }
}
