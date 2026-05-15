import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  // ── Helper: wraps data source calls in try/catch ──────────────────────

  Future<Either<Failure, T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) =>
      _safeCall(() => remoteDataSource.login(email, password));

  @override
  Future<Either<Failure, UserEntity>> register(Map<String, dynamic> userData) =>
      _safeCall(() => remoteDataSource.register(userData));

  @override
  Future<Either<Failure, UserEntity>> verifyEmail(String email, String code) =>
      _safeCall(() => remoteDataSource.verifyEmail(email, code));

  @override
  Future<Either<Failure, String>> resendEmailVerification(String email) =>
      _safeCall(() => remoteDataSource.resendEmailVerification(email));

  @override
  Future<Either<Failure, void>> logout(String refreshToken) =>
      _safeCall(() => remoteDataSource.logout(refreshToken));

  @override
  Future<Either<Failure, void>> forgotPassword(String email) =>
      _safeCall(() => remoteDataSource.forgotPassword(email));

  @override
  Future<Either<Failure, void>> verifyResetOtp(String email, String code) =>
      _safeCall(() => remoteDataSource.verifyResetOtp(email, code));

  @override
  Future<Either<Failure, void>> resetPassword(
    String email,
    String code,
    String newPassword,
  ) =>
      _safeCall(() => remoteDataSource.resetPassword(email, code, newPassword));

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle(
    String idToken,
    String role,
  ) => _safeCall(() => remoteDataSource.signInWithGoogle(idToken, role));

  @override
  Future<Either<Failure, RefreshTokenResult>> refreshToken(
    String refreshToken,
  ) => _safeCall(() async {
    final tokens = await remoteDataSource.refreshToken(refreshToken);
    return RefreshTokenResult(
      accessToken: tokens['accessToken'] ?? '',
      newRefreshToken: tokens['refreshToken'] ?? '',
    );
  });

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    // TODO: implement logic to get cached user or check session
    throw UnimplementedError();
  }
}
