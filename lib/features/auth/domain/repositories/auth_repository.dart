import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../entities/user_entity.dart';
import '../usecases/register_usecase.dart';

/// Contract for Authentication Repository
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> register(RegisterParams params);
  Future<Either<Failure, UserEntity>> verifyEmail(String email, String code);
  Future<Either<Failure, String>> resendEmailVerification(String email);
  Future<Either<Failure, void>> logout(String refreshToken);
  Future<Either<Failure, void>> forgotPassword(String email);
  Future<Either<Failure, void>> verifyResetOtp(String email, String code);
  Future<Either<Failure, void>> resetPassword(
    String email,
    String code,
    String newPassword,
  );
  Future<Either<Failure, void>> changePassword(
    String currentPassword,
    String newPassword,
  );
  Future<Either<Failure, UserEntity>> signInWithGoogle(
    String idToken,
    String role,
  );

  /// Refresh access/refresh tokens using the current refresh token.
  Future<Either<Failure, RefreshTokenResult>> refreshToken(String refreshToken);
}

/// Result of a token refresh
class RefreshTokenResult {
  final String accessToken;
  final String newRefreshToken;
  RefreshTokenResult({
    required this.accessToken,
    required this.newRefreshToken,
  });
}
