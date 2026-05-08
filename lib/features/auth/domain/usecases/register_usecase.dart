import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterParams {
  final String name;
  final String username;
  final String email;
  final String dob;
  final String password;
  final String phone;
  final int gender;
  final String role;

  RegisterParams({
    required this.name,
    required this.username,
    required this.email,
    required this.dob,
    required this.password,
    required this.phone,
    required this.gender,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'username': username,
        'email': email,
        'dob': dob,
        'password': password,
        'phone': phone,
        'gender': gender,
        'role': role,
      };
}

class RegisterUseCase implements UseCase<UserEntity, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    return await repository.register(params.toJson());
  }
}
