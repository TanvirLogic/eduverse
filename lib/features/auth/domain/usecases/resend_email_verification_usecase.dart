import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class ResendEmailVerificationUseCase implements UseCase<void, String> {
  final AuthRepository repository;

  ResendEmailVerificationUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String email) async {
    return await repository.resendEmailVerification(email);
  }
}
