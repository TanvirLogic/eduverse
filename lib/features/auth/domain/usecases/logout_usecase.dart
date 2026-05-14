import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class LogoutUseCase implements UseCase<void, String> {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String refreshToken) async {
    if (refreshToken.isEmpty)
      return Left(ValidationFailure('No active session'));
    return await repository.logout(refreshToken);
  }
}
