import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class VerifyResetOtpParams {
  final String email;
  final String code;

  VerifyResetOtpParams({required this.email, required this.code});
}

class VerifyResetOtpUseCase implements UseCase<void, VerifyResetOtpParams> {
  final AuthRepository repository;

  VerifyResetOtpUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(VerifyResetOtpParams params) async {
    return await repository.verifyResetOtp(params.email, params.code);
  }
}
