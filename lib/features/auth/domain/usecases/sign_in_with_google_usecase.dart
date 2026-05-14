import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignInWithGoogleParams {
  final String idToken;
  final String role;
  SignInWithGoogleParams({required this.idToken, required this.role});
}

class SignInWithGoogleUseCase
    implements UseCase<UserEntity, SignInWithGoogleParams> {
  final AuthRepository repository;

  SignInWithGoogleUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(
    SignInWithGoogleParams params,
  ) async {
    if (params.idToken.isEmpty)
      return Left(ValidationFailure('Google sign-in failed'));
    return await repository.signInWithGoogle(params.idToken, params.role);
  }
}
