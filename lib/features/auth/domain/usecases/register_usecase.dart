import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Params for registration — kept in domain but toJson is moved to data layer.
class RegisterParams {
  final String name;
  final String username;
  final String email;
  final String dob;
  final String password;
  final String? phone;
  final int gender;
  final String role;

  RegisterParams({
    required this.name,
    required this.username,
    required this.email,
    required this.dob,
    required this.password,
    this.phone,
    required this.gender,
    required this.role,
  });
}

class RegisterUseCase implements UseCase<UserEntity, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    // Input validation
    if (params.email.isEmpty)
      return Left(ValidationFailure('Email is required'));
    if (params.password.isEmpty)
      return Left(ValidationFailure('Password is required'));
    if (params.password.length < 6) {
      return Left(ValidationFailure('Password must be at least 6 characters'));
    }
    if (params.name.isEmpty) return Left(ValidationFailure('Name is required'));
    if (params.username.isEmpty)
      return Left(ValidationFailure('Username is required'));

    // Convert to JSON in the data layer via a helper
    final userData = _paramsToJson(params);
    return await repository.register(userData);
  }

  /// Convert params to JSON map (data-layer concern, kept here for simplicity).
  /// In a larger app, move this to a separate mapper in the data layer.
  Map<String, dynamic> _paramsToJson(RegisterParams params) {
    final data = <String, dynamic>{
      'name': params.name,
      'username': params.username,
      'email': params.email,
      'dob': params.dob,
      'password': params.password,
      'gender': params.gender,
      'role': params.role,
    };
    if (params.phone != null && params.phone!.isNotEmpty) {
      data['phone'] = params.phone;
    }
    return data;
  }
}
