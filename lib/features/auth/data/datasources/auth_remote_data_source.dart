import 'package:http/http.dart' as http;

import '../../../../global/core/data/base_remote_data_source.dart';
import '../../../../global/core/error/failures.dart';
import '../models/user_model.dart';
import 'auth_endpoints.dart';

/// Interface for Remote Authentication Data Source
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(Map<String, dynamic> userData);
  Future<UserModel> verifyEmail(String email, String code);
  Future<String> resendEmailVerification(String email);
  Future<Map<String, String>> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
  Future<void> forgotPassword(String email);
  Future<void> verifyResetOtp(String email, String code);
  Future<void> resetPassword(String email, String code, String newPassword);
  Future<void> changePassword(String currentPassword, String newPassword);
  Future<UserModel> signInWithGoogle(String idToken, String role);
}

/// Implementation of Remote Authentication Data Source using HTTP
class AuthRemoteDataSourceImpl extends BaseRemoteDataSource
    implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required http.Client client})
    : super(client: client);

  // ── Auth endpoints ────────────────────────────────────────────────────

  @override
  Future<UserModel> login(String email, String password) async {
    final body = await post(
      AuthEndpoints.login,
      body: {'email': email, 'password': password},
    );

    if (body['success'] != true) {
      final message = body['message']?.toString() ?? '';
      if (message.contains('Email not verified')) {
        throw ServerFailure('EMAIL_NOT_VERIFIED');
      }
    }

    final data = extractData(body);
    return UserModel.fromJson(
      data['user'] as Map<String, dynamic>,
      token: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }

  @override
  Future<UserModel> register(Map<String, dynamic> userData) async {
    final body = await post(AuthEndpoints.register, body: userData);
    final data = extractData(body);

    return UserModel(
      id: data['userId']?.toString() ?? '',
      email: userData['email'] ?? '',
      firstName: userData['first_name'] ?? '',
      lastName: userData['last_name'] ?? '',
      token: '',
    );
  }

  @override
  Future<UserModel> verifyEmail(String email, String code) async {
    final body = await post(
      AuthEndpoints.verifyEmail,
      body: {'email': email, 'code': code},
    );
    final data = extractData(body);

    return UserModel(
      id: '',
      email: email,
      firstName: '',
      lastName: '',
      token: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }

  @override
  Future<String> resendEmailVerification(String email) async {
    final body = await post(
      AuthEndpoints.resendEmailVerification,
      body: {'email': email},
    );
    extractData(body);
    // Return the API message (e.g. "A New OTP sent" or "Email is already verified")
    return body['message']?.toString() ?? 'Verification code sent';
  }

  @override
  Future<Map<String, String>> refreshToken(String refreshToken) async {
    final body = await post(
      AuthEndpoints.refreshToken,
      body: {'refreshToken': refreshToken},
    );
    final data = extractData(body);
    return {
      'accessToken': data['accessToken']?.toString() ?? '',
      'refreshToken': data['refreshToken']?.toString() ?? '',
    };
  }

  @override
  Future<void> logout(String refreshToken) async {
    await post(AuthEndpoints.logout, body: {'refreshToken': refreshToken});
  }

  @override
  Future<void> forgotPassword(String email) async {
    final body = await post(AuthEndpoints.forgotPassword, body: {'email': email});
    extractData(body);
  }

  @override
  Future<void> verifyResetOtp(String email, String code) async {
    final body = await post(
      AuthEndpoints.verifyResetOtp,
      body: {'email': email, 'code': code},
    );
    extractData(body);
  }

  @override
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    final body = await post(
      AuthEndpoints.resetPassword,
      body: {'email': email, 'code': code, 'newPassword': newPassword},
    );
    extractData(body);
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    final body = await post(
      AuthEndpoints.changePassword,
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    extractData(body);
  }

  @override
  Future<UserModel> signInWithGoogle(String idToken, String role) async {
    final body = await post(
      AuthEndpoints.googleAuth,
      body: {'idToken': idToken, 'role': role},
    );
    final data = extractData(body);

    return UserModel.fromJson(
      data['user'] as Map<String, dynamic>,
      token: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }
}
