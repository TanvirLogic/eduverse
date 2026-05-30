import 'package:dartz/dartz.dart';
import '../../../../global/core/data/base_repository.dart';
import '../../../../global/core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/register_usecase.dart';
import '../datasources/auth_remote_data_source.dart';
import '../mappers/register_params_mapper.dart';

class AuthRepositoryImpl with BaseRepository implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) =>
      safeCall(() => remoteDataSource.login(email, password));

  @override
  Future<Either<Failure, UserEntity>> register(RegisterParams params) =>
      safeCall(() => remoteDataSource.register(registerParamsToJson(params)));

  @override
  Future<Either<Failure, UserEntity>> verifyEmail(String email, String code) =>
      safeCall(() => remoteDataSource.verifyEmail(email, code));

  @override
  Future<Either<Failure, String>> resendEmailVerification(String email) =>
      safeCall(() => remoteDataSource.resendEmailVerification(email));

  @override
  Future<Either<Failure, void>> logout(String refreshToken) =>
      safeCall(() => remoteDataSource.logout(refreshToken));

  @override
  Future<Either<Failure, void>> forgotPassword(String email) =>
      safeCall(() => remoteDataSource.forgotPassword(email));

  @override
  Future<Either<Failure, void>> verifyResetOtp(String email, String code) =>
      safeCall(() => remoteDataSource.verifyResetOtp(email, code));

  @override
  Future<Either<Failure, void>> resetPassword(
    String email,
    String code,
    String newPassword,
  ) => safeCall(() => remoteDataSource.resetPassword(email, code, newPassword));

  @override
  Future<Either<Failure, void>> changePassword(
    String currentPassword,
    String newPassword,
  ) => safeCall(() => remoteDataSource.changePassword(currentPassword, newPassword));

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle(
    String idToken,
    String role,
  ) => safeCall(() => remoteDataSource.signInWithGoogle(idToken, role));

  @override
  Future<Either<Failure, RefreshTokenResult>> refreshToken(
    String refreshToken,
  ) => safeCall(() async {
    final tokens = await remoteDataSource.refreshToken(refreshToken);
    return RefreshTokenResult(
      accessToken: tokens['accessToken'] ?? '',
      newRefreshToken: tokens['refreshToken'] ?? '',
    );
  });
}
