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
  final String? phone; // Made optional
  final int gender;
  final String role;

  RegisterParams({
    required this.name,
    required this.username,
    required this.email,
    required this.dob,
    required this.password,
    this.phone, // Optional
    required this.gender,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'username': username,
      'email': email,
      'dob': dob,
      'password': password,
      'gender': gender,
      'role': role,
    };
    // Only include phone if it's not null and not empty
    if (phone != null && phone!.isNotEmpty) {
      data['phone'] = phone;
    }
    return data;
  }
}

class RegisterUseCase implements UseCase<UserEntity, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    return await repository.register(params.toJson());
  }
}
