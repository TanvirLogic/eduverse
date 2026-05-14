import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class VerifyEmailParams {
  final String email;
  final String code;
  VerifyEmailParams({required this.email, required this.code});
}

class VerifyEmailUseCase implements UseCase<UserEntity, VerifyEmailParams> {
  final AuthRepository repository;

  VerifyEmailUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(VerifyEmailParams params) async {
    if (params.email.isEmpty)
      return Left(ValidationFailure('Email is required'));
    if (params.code.isEmpty)
      return Left(ValidationFailure('Verification code is required'));
    return await repository.verifyEmail(params.email, params.code);
  }
}
