import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Params for refreshing tokens
class RefreshTokenParams {
  final String refreshToken;
  RefreshTokenParams({required this.refreshToken});
}

class RefreshTokenUseCase
    implements UseCase<RefreshTokenResult, RefreshTokenParams> {
  final AuthRepository repository;

  RefreshTokenUseCase(this.repository);

  @override
  Future<Either<Failure, RefreshTokenResult>> call(
    RefreshTokenParams params,
  ) async {
    if (params.refreshToken.isEmpty) {
      return Left(ValidationFailure('No refresh token available'));
    }
    return await repository.refreshToken(params.refreshToken);
  }
}
