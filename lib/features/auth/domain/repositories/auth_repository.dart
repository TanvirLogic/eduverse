import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../entities/user_entity.dart';

/// Contract for Authentication Repository
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> register(Map<String, dynamic> userData);
  Future<Either<Failure, UserEntity>> verifyEmail(String email, String code);
  Future<Either<Failure, void>> resendEmailVerification(String email);
  Future<Either<Failure, void>> logout(String refreshToken);
  Future<Either<Failure, void>> forgotPassword(String email);
  Future<Either<Failure, void>> verifyResetOtp(String email, String code);
  Future<Either<Failure, void>> resetPassword(
    String email,
    String code,
    String newPassword,
  );
  Future<Either<Failure, UserEntity>> signInWithGoogle(String idToken);
  Future<Either<Failure, UserEntity>> getCurrentUser();
}
