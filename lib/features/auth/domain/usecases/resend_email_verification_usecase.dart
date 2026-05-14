import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class ResendEmailVerificationUseCase implements UseCase<String, String> {
  final AuthRepository repository;

  ResendEmailVerificationUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(String email) async {
    if (email.isEmpty) return Left(ValidationFailure('Email is required'));
    return await repository.resendEmailVerification(email);
  }
}
