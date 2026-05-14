import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;
  LoginParams({required this.email, required this.password});
}

class LoginUseCase implements UseCase<UserEntity, LoginParams> {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    // Input validation
    if (params.email.isEmpty) {
      return Left(ValidationFailure('Email is required'));
    }
    if (params.password.isEmpty) {
      return Left(ValidationFailure('Password is required'));
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(params.email)) {
      return Left(ValidationFailure('Invalid email format'));
    }
    return await repository.login(params.email, params.password);
  }
}
